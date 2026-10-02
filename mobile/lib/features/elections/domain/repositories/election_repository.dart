import '../entities/election.dart';
import '../entities/election_results.dart';
import '../entities/vote_receipt.dart';

/// Contract for election browsing and vote casting.
///
/// Implementations throw [ElectionFailure] on any error.
abstract interface class ElectionRepository {
  /// Elections visible to the authenticated voter.
  Future<List<Election>> getElections();

  Future<Election> getElection(String electionId);

  /// Casts a ballot for [candidateId]; returns the ledger receipt.
  Future<VoteReceipt> castVote({
    required String electionId,
    required String candidateId,
  });

  /// The authenticated voter's receipt for [electionId].
  Future<VoteReceipt> getMyReceipt(String electionId);

  Future<ElectionResults> getResults(String electionId);
}
