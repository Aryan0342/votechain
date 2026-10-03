import 'package:votechain_mobile/l10n/generated/app_localizations_en.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/elections/data/election_remote_data_source.dart';
import 'package:votechain_mobile/features/elections/data/election_repository_impl.dart';
import 'package:votechain_mobile/features/elections/data/models/election_model.dart';
import 'package:votechain_mobile/features/elections/data/models/election_results_model.dart';
import 'package:votechain_mobile/features/elections/data/models/vote_receipt_model.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';
import 'package:votechain_mobile/features/elections/domain/failures/election_failure.dart';
import 'package:votechain_mobile/features/elections/presentation/formatters/election_formatters.dart';
import 'package:votechain_mobile/features/elections/presentation/providers/election_list_filter.dart';

import 'election_fakes.dart';

Map<String, dynamic> electionJson({
  String id = 'e1',
  String phase = 'active',
  bool hasVoted = false,
}) {
  return {
    '_id': id,
    'title': 'National Assembly 2026',
    'description': 'General election',
    'startDate': '2026-10-01T08:00:00.000Z',
    'endDate': '2026-10-03T18:00:00.000Z',
    'status': 'published',
    'phase': phase,
    'candidates': [
      {
        '_id': 'c1',
        'name': 'Arslan Khalid',
        'party': 'Progressive Alliance',
        'symbol': 'Lamp',
        'manifesto': 'Transparency',
      },
      {'_id': 'c2', 'name': 'Sarah Ahmed'},
    ],
    'hasVoted': hasVoted,
    'createdAt': '2026-09-01T00:00:00.000Z',
    'updatedAt': '2026-09-01T00:00:00.000Z',
  };
}

const receiptJson = {
  'receiptId': 'r1',
  'electionId': 'e1',
  'electionTitle': 'National Assembly 2026',
  'candidateId': 'c1',
  'candidateName': 'Arslan Khalid',
  'candidateParty': 'Progressive Alliance',
  'sequence': 12,
  'receiptHash': 'abc123',
  'previousHash': 'def456',
  'castAt': '2026-10-02T10:30:00.000Z',
};

/// Dio adapter that answers from a route table and records requests.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, (int, Map<String, dynamic>)> routes;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.path}';
    final (status, body) = routes[key] ??
        (404, {'success': false, 'message': 'No route $key'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(ElectionRepositoryImpl, _FakeAdapter) buildRepository(
  Map<String, (int, Map<String, dynamic>)> routes,
) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return (
    ElectionRepositoryImpl(remoteDataSource: ElectionRemoteDataSource(dio)),
    adapter,
  );
}

void main() {
  group('JSON models', () {
    test('ElectionModel maps every field and candidate', () {
      final election = ElectionModel.fromJson(
        electionJson(phase: 'closed', hasVoted: true),
      ).toEntity();

      expect(election.id, 'e1');
      expect(election.title, 'National Assembly 2026');
      expect(election.phase, ElectionPhase.closed);
      expect(election.hasVoted, isTrue);
      expect(election.startDate, DateTime.utc(2026, 10, 1, 8));
      expect(election.candidates, hasLength(2));
      expect(election.candidates.first.party, 'Progressive Alliance');
      expect(election.candidates.first.symbol, 'Lamp');
      expect(election.candidates.last.party, isNull);
      expect(election.candidates.last.initials, 'SA');
    });

    test('ElectionModel tolerates missing optional fields', () {
      final election = ElectionModel.fromJson(const {'_id': 'x'}).toEntity();
      expect(election.title, isEmpty);
      expect(election.candidates, isEmpty);
      expect(election.hasVoted, isFalse);
      expect(election.phase, ElectionPhase.upcoming);
    });

    test('VoteReceiptModel maps receipt fields', () {
      final receipt = VoteReceiptModel.fromJson(receiptJson).toEntity();
      expect(receipt.receiptId, 'r1');
      expect(receipt.sequence, 12);
      expect(receipt.receiptHash, 'abc123');
      expect(receipt.previousHash, 'def456');
      expect(receipt.candidateParty, 'Progressive Alliance');
      expect(receipt.castAt, DateTime.utc(2026, 10, 2, 10, 30));
    });

    test('ElectionResultsModel sorts candidates by votes', () {
      final results = ElectionResultsModel.fromJson(const {
        'totalVotes': 3,
        'candidates': [
          {'candidateId': 'c2', 'name': 'B', 'votes': 1, 'percentage': 33.33},
          {'candidateId': 'c1', 'name': 'A', 'votes': 2, 'percentage': 66.67},
        ],
      }).toEntity();

      expect(results.totalVotes, 3);
      expect(results.candidates.map((c) => c.candidateId), ['c1', 'c2']);
      expect(results.candidates.first.percentage, closeTo(66.67, 0.001));
    });
  });

  group('Election.primaryAction', () {
    test('resolves per phase and vote state', () {
      expect(buildElection().primaryAction, ElectionAction.vote);
      expect(
        buildElection(hasVoted: true).primaryAction,
        ElectionAction.viewReceipt,
      );
      expect(
        buildElection(phase: ElectionPhase.upcoming).primaryAction,
        ElectionAction.awaitingStart,
      );
      expect(
        buildElection(phase: ElectionPhase.ended).primaryAction,
        ElectionAction.viewResults,
      );
      expect(
        buildElection(phase: ElectionPhase.closed).primaryAction,
        ElectionAction.viewResults,
      );
    });
  });

  group('ElectionRepositoryImpl', () {
    test('getElections parses the envelope', () async {
      final (repository, _) = buildRepository({
        'GET /api/v1/elections': (
          200,
          {
            'success': true,
            'data': {
              'elections': [electionJson(), electionJson(id: 'e2')],
            },
          },
        ),
      });

      final elections = await repository.getElections();
      expect(elections.map((e) => e.id), ['e1', 'e2']);
    });

    test('castVote posts candidateId and returns the receipt', () async {
      final (repository, adapter) = buildRepository({
        'POST /api/v1/elections/e1/votes': (
          201,
          {
            'success': true,
            'data': {'receipt': receiptJson},
          },
        ),
      });

      final receipt = await repository.castVote(
        electionId: 'e1',
        candidateId: 'c1',
      );

      expect(receipt.sequence, 12);
      expect(adapter.requests.single.data, {'candidateId': 'c1'});
    });

    test('409 already voted maps to ElectionFailure with API message',
        () async {
      final (repository, _) = buildRepository({
        'POST /api/v1/elections/e1/votes': (
          409,
          {
            'success': false,
            'message': 'You have already voted in this election',
            'data': null,
            'errors': null,
          },
        ),
      });

      await expectLater(
        repository.castVote(electionId: 'e1', candidateId: 'c1'),
        throwsA(
          isA<ElectionFailure>()
              .having((f) => f.statusCode, 'statusCode', 409)
              .having((f) => f.isAlreadyVoted, 'isAlreadyVoted', isTrue)
              .having(
                (f) => f.message,
                'message',
                'You have already voted in this election',
              ),
        ),
      );
    });

    test('409 voting not open is not treated as already voted', () async {
      final (repository, _) = buildRepository({
        'POST /api/v1/elections/e1/votes': (
          409,
          {'success': false, 'message': 'Voting is not open for this election'},
        ),
      });

      await expectLater(
        repository.castVote(electionId: 'e1', candidateId: 'c1'),
        throwsA(
          isA<ElectionFailure>()
              .having((f) => f.isAlreadyVoted, 'isAlreadyVoted', isFalse),
        ),
      );
    });

    test('getMyReceipt 404 maps to not found', () async {
      final (repository, _) = buildRepository({});
      await expectLater(
        repository.getMyReceipt('e1'),
        throwsA(isA<ElectionFailure>().having((f) => f.isNotFound, '404', true)),
      );
    });

    test('getResults hits the results endpoint', () async {
      final (repository, _) = buildRepository({
        'GET /api/v1/elections/e1/results': (
          200,
          {
            'success': true,
            'data': {
              'results': {'totalVotes': 0, 'candidates': []},
            },
          },
        ),
      });

      final results = await repository.getResults('e1');
      expect(results.totalVotes, 0);
    });
  });

  group('ElectionListQuery', () {
    final elections = [
      buildElection(id: 'a', title: 'City Council'),
      buildElection(id: 'u', title: 'Senate', phase: ElectionPhase.upcoming),
      buildElection(id: 'e', title: 'Board', phase: ElectionPhase.ended),
      buildElection(id: 'c', title: 'Union', phase: ElectionPhase.closed),
    ];

    test('filters by phase (Ended includes closed)', () {
      List<String> ids(ElectionListFilter filter) =>
          ElectionListQuery(filter: filter).apply(elections).map((e) => e.id).toList();

      expect(ids(ElectionListFilter.all), ['a', 'u', 'e', 'c']);
      expect(ids(ElectionListFilter.active), ['a']);
      expect(ids(ElectionListFilter.upcoming), ['u']);
      expect(ids(ElectionListFilter.ended), ['e', 'c']);
    });

    test('searches title and candidate names case-insensitively', () {
      expect(
        const ElectionListQuery(search: 'senate').apply(elections).single.id,
        'u',
      );
      expect(
        const ElectionListQuery(search: 'arslan').apply(elections),
        hasLength(4),
      );
    });
  });

  group('ElectionFormatters', () {
    test('timing copy per phase', () {
      expect(
        ElectionFormatters.timing(AppLocalizationsEn(), buildElection(), testNow),
        'Ends in 14h 20m',
      );
      expect(
        ElectionFormatters.duration(
          AppLocalizationsEn(),
          const Duration(days: 2, hours: 3),
        ),
        '2d 3h',
      );
      expect(
        ElectionFormatters.timing(
          AppLocalizationsEn(),
          buildElection(phase: ElectionPhase.closed),
          testNow,
        ),
        'Closed',
      );
    });

    test('truncates hashes and formats percentages', () {
      expect(
        ElectionFormatters.truncateHash('0123456789abcdef0123456789'),
        '01234567…23456789',
      );
      expect(ElectionFormatters.truncateHash('short'), 'short');
      expect(ElectionFormatters.percentage(50), '50%');
      expect(ElectionFormatters.percentage(66.666), '66.7%');
    });
  });
}
