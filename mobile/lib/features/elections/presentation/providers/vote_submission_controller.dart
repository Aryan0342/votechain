import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/vote_receipt.dart';
import '../../domain/failures/election_failure.dart';
import '../../domain/repositories/election_repository.dart';
import 'election_providers.dart';

/// State of a single ballot submission.
class VoteSubmissionState {
  const VoteSubmissionState({
    this.isSubmitting = false,
    this.receipt,
    this.errorMessage,
    this.alreadyVoted = false,
  });

  final bool isSubmitting;

  /// Set once the vote is recorded.
  final VoteReceipt? receipt;
  final String? errorMessage;

  /// The API rejected the ballot because this voter already voted.
  final bool alreadyVoted;
}

/// Casts a ballot exactly once; guards against duplicate submissions.
class VoteSubmissionController extends StateNotifier<VoteSubmissionState> {
  VoteSubmissionController({
    required ElectionRepository repository,
    required String electionId,
    required void Function() onVoteRecorded,
  })  : _repository = repository,
        _electionId = electionId,
        _onVoteRecorded = onVoteRecorded,
        super(const VoteSubmissionState());

  final ElectionRepository _repository;
  final String _electionId;
  final void Function() _onVoteRecorded;

  /// Submits the ballot. No-op while a request is in flight or after success.
  Future<void> submit(String candidateId) async {
    if (state.isSubmitting || state.receipt != null) return;

    state = const VoteSubmissionState(isSubmitting: true);
    try {
      final receipt = await _repository.castVote(
        electionId: _electionId,
        candidateId: candidateId,
      );
      _onVoteRecorded();
      if (!mounted) return;
      state = VoteSubmissionState(receipt: receipt);
    } on ElectionFailure catch (failure) {
      if (failure.isAlreadyVoted) _onVoteRecorded();
      if (!mounted) return;
      state = VoteSubmissionState(
        errorMessage: failure.message,
        alreadyVoted: failure.isAlreadyVoted,
      );
    } catch (_) {
      if (!mounted) return;
      state = const VoteSubmissionState(
        errorMessage: 'Unable to record your vote. Please try again.',
      );
    }
  }
}

final voteSubmissionControllerProvider = StateNotifierProvider.autoDispose
    .family<VoteSubmissionController, VoteSubmissionState, String>(
  (ref, electionId) => VoteSubmissionController(
    repository: ref.watch(electionRepositoryProvider),
    electionId: electionId,
    onVoteRecorded: () {
      // Refresh hasVoted everywhere it is shown.
      ref.invalidate(electionsProvider);
      ref.invalidate(electionDetailProvider(electionId));
      ref.invalidate(voteReceiptProvider(electionId));
    },
  ),
);
