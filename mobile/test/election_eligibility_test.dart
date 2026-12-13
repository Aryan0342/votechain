import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/elections/data/models/election_model.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';

Map<String, dynamic> _json({required String phase, Object? eligible}) => {
      '_id': 'e1',
      'title': 'Student Council',
      'startDate': '2026-01-01T00:00:00.000Z',
      'endDate': '2026-01-02T00:00:00.000Z',
      'phase': phase,
      'candidates': const [],
      'hasVoted': false,
      if (eligible != null) 'eligible': eligible,
    };

void main() {
  test('an election the voter is not in a group for cannot be voted in', () {
    final election =
        ElectionModel.fromJson(_json(phase: 'active', eligible: false))
            .toEntity();

    expect(election.canVote, isFalse);
    expect(election.primaryAction, ElectionAction.notEligible);
  });

  test('results of a restricted election are still open to everyone', () {
    final election =
        ElectionModel.fromJson(_json(phase: 'ended', eligible: false))
            .toEntity();

    expect(election.primaryAction, ElectionAction.viewResults);
  });

  test('a server that sends no eligibility means everyone may vote', () {
    final election =
        ElectionModel.fromJson(_json(phase: 'active')).toEntity();

    expect(election.eligible, isTrue);
    expect(election.primaryAction, ElectionAction.vote);
  });
}
