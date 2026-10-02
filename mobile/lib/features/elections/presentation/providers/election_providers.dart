import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/election_remote_data_source.dart';
import '../../data/election_repository_impl.dart';
import '../../domain/entities/election.dart';
import '../../domain/entities/election_results.dart';
import '../../domain/entities/vote_receipt.dart';
import '../../domain/repositories/election_repository.dart';
import 'election_list_filter.dart';

final electionRemoteDataSourceProvider =
    Provider<ElectionRemoteDataSource>((ref) {
  return ElectionRemoteDataSource(ref.watch(dioProvider));
});

final electionRepositoryProvider = Provider<ElectionRepository>((ref) {
  return ElectionRepositoryImpl(
    remoteDataSource: ref.watch(electionRemoteDataSourceProvider),
  );
});

/// Current time source — overridable in tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Elections visible to the signed-in voter.
final electionsProvider = FutureProvider.autoDispose<List<Election>>((ref) {
  return ref.watch(electionRepositoryProvider).getElections();
});

/// Filter/search state for the list, keyed by its initial filter.
class ElectionListQueryController extends StateNotifier<ElectionListQuery> {
  ElectionListQueryController(ElectionListFilter initialFilter)
      : super(ElectionListQuery(filter: initialFilter));

  void setFilter(ElectionListFilter filter) =>
      state = state.copyWith(filter: filter);

  void setSearch(String search) => state = state.copyWith(search: search);
}

final electionListQueryProvider = StateNotifierProvider.autoDispose.family<
    ElectionListQueryController, ElectionListQuery, ElectionListFilter>(
  (ref, initialFilter) => ElectionListQueryController(initialFilter),
);

/// Elections after applying the list's filter chip and search query.
final filteredElectionsProvider = Provider.autoDispose
    .family<AsyncValue<List<Election>>, ElectionListFilter>(
  (ref, initialFilter) {
    final query = ref.watch(electionListQueryProvider(initialFilter));
    return ref.watch(electionsProvider).whenData(query.apply);
  },
);

/// A single election (fresh from the API).
final electionDetailProvider =
    FutureProvider.autoDispose.family<Election, String>((ref, electionId) {
  return ref.watch(electionRepositoryProvider).getElection(electionId);
});

/// Candidate currently selected on the ballot, per election.
final ballotSelectionProvider =
    StateProvider.autoDispose.family<String?, String>((ref, _) => null);

/// The voter's receipt for an election (`GET …/votes/me`).
final voteReceiptProvider =
    FutureProvider.autoDispose.family<VoteReceipt, String>((ref, electionId) {
  return ref.watch(electionRepositoryProvider).getMyReceipt(electionId);
});

/// Final results for an ended/closed election.
final electionResultsProvider = FutureProvider.autoDispose
    .family<ElectionResults, String>((ref, electionId) {
  return ref.watch(electionRepositoryProvider).getResults(electionId);
});
