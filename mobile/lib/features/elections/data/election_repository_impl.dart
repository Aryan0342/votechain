import '../domain/entities/election.dart';
import '../domain/entities/election_results.dart';
import '../domain/entities/vote_receipt.dart';
import '../domain/repositories/election_repository.dart';
import 'election_remote_data_source.dart';

/// Backend-backed [ElectionRepository]; errors surface as [ElectionFailure].
class ElectionRepositoryImpl implements ElectionRepository {
  ElectionRepositoryImpl({required ElectionRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  final ElectionRemoteDataSource _remote;

  @override
  Future<List<Election>> getElections() => _guard(() async {
        final models = await _remote.getElections();
        return models.map((model) => model.toEntity()).toList(growable: false);
      });

  @override
  Future<Election> getElection(String electionId) => _guard(
        () async => (await _remote.getElection(electionId)).toEntity(),
      );

  @override
  Future<VoteReceipt> castVote({
    required String electionId,
    required String candidateId,
  }) =>
      _guard(
        () async => (await _remote.castVote(
          electionId: electionId,
          candidateId: candidateId,
        ))
            .toEntity(),
      );

  @override
  Future<VoteReceipt> getMyReceipt(String electionId) => _guard(
        () async => (await _remote.getMyReceipt(electionId)).toEntity(),
      );

  @override
  Future<ElectionResults> getResults(String electionId) => _guard(
        () async => (await _remote.getResults(electionId)).toEntity(),
      );

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (error) {
      throw ElectionRemoteDataSource.mapException(error);
    }
  }
}
