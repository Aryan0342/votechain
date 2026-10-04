import 'dart:async';

import 'package:votechain_mobile/features/elections/domain/entities/candidate.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election.dart';
import 'package:votechain_mobile/features/elections/domain/entities/election_results.dart';
import 'package:votechain_mobile/features/elections/domain/entities/vote_receipt.dart';
import 'package:votechain_mobile/features/elections/domain/failures/election_failure.dart';
import 'package:votechain_mobile/features/elections/domain/repositories/election_repository.dart';

final testNow = DateTime.utc(2026, 10, 2, 12);

const candidateA = Candidate(
  id: 'c1',
  name: 'Arslan Khalid',
  party: 'Progressive Alliance',
  symbol: 'Lamp',
  manifesto: 'Digital transparency for all.',
);
const candidateB = Candidate(id: 'c2', name: 'Sarah Ahmed');

Election buildElection({
  String id = 'e1',
  String title = 'National Assembly 2026',
  ElectionPhase phase = ElectionPhase.active,
  bool hasVoted = false,
  List<Candidate> candidates = const [candidateA, candidateB],
}) {
  return Election(
    id: id,
    title: title,
    description: 'Description of $title',
    startDate: testNow.subtract(const Duration(hours: 2)),
    endDate: testNow.add(const Duration(hours: 14, minutes: 20)),
    phase: phase,
    candidates: candidates,
    hasVoted: hasVoted,
  );
}

VoteReceipt buildReceipt({String electionId = 'e1'}) {
  return VoteReceipt(
    receiptId: 'r1',
    electionId: electionId,
    electionTitle: 'National Assembly 2026',
    candidateId: 'c1',
    candidateName: 'Arslan Khalid',
    candidateParty: 'Progressive Alliance',
    sequence: 7,
    receiptHash: 'a' * 64,
    previousHash: 'b' * 64,
    castAt: testNow,
  );
}

/// In-memory [ElectionRepository] for widget tests.
class FakeElectionRepository implements ElectionRepository {
  FakeElectionRepository({
    required this.elections,
    this.castVoteHandler,
    this.results,
  });

  /// Results returned by [getResults]; a small default when null.
  ElectionResults? results;

  List<Election> elections;

  /// Overrides the cast-vote behaviour (e.g. throw or delay).
  Future<VoteReceipt> Function(String electionId, String candidateId)?
      castVoteHandler;

  final List<String> castVoteCalls = [];

  @override
  Future<List<Election>> getElections() async => elections;

  @override
  Future<Election> getElection(String electionId) async {
    return elections.firstWhere(
      (election) => election.id == electionId,
      orElse: () => throw const ElectionFailure(
        'Election not found',
        statusCode: 404,
      ),
    );
  }

  @override
  Future<VoteReceipt> castVote({
    required String electionId,
    required String candidateId,
  }) {
    castVoteCalls.add('$electionId:$candidateId');
    final handler = castVoteHandler;
    if (handler != null) return handler(electionId, candidateId);
    return Future.value(buildReceipt(electionId: electionId));
  }

  @override
  Future<VoteReceipt> getMyReceipt(String electionId) async =>
      buildReceipt(electionId: electionId);

  @override
  Future<ElectionResults> getResults(String electionId) async {
    return results ??
        const ElectionResults(
          totalVotes: 3,
          candidates: [
            CandidateResult(
              candidateId: 'c1',
              name: 'Arslan Khalid',
              votes: 2,
              percentage: 66.7,
            ),
            CandidateResult(
              candidateId: 'c2',
              name: 'Sarah Ahmed',
              votes: 1,
              percentage: 33.3,
            ),
          ],
        );
  }
}
