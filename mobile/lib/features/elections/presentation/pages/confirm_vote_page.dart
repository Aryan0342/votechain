// Stitch: confirm-vote.png (+ recording-vote.png while submitting)

import '../../../../shared/widgets/votechain_content_text.dart';
import '../widgets/candidate_symbol_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/candidate.dart';
import '../../domain/entities/election.dart';
import '../elections_routes.dart';
import '../providers/election_providers.dart';
import '../providers/vote_submission_controller.dart';
import '../widgets/recording_vote_view.dart';
import 'choose_candidate_page.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/error_messages.dart';
import '../../../../theme/app_typography.dart';

/// Review step before the ballot is cast.
class ConfirmVotePage extends ConsumerWidget {
  const ConfirmVotePage({
    super.key,
    required this.electionId,
    required this.candidateId,
  });

  final String electionId;
  final String candidateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final submissionProvider = voteSubmissionControllerProvider(electionId);
    final submission = ref.watch(submissionProvider);
    final isBusy = submission.isSubmitting || submission.receipt != null;

    ref.listen<VoteSubmissionState>(submissionProvider, (previous, next) {
      final receipt = next.receipt;
      if (receipt != null && previous?.receipt == null) {
        // Receipt replaces the confirm/recording steps in the back stack.
        context.go(ElectionsRoutes.receipt(electionId), extra: receipt);
        return;
      }
      if (next.alreadyVoted && !(previous?.alreadyVoted ?? false)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.localize(
                next.errorMessage ?? context.l10n.confirmAlreadyVoted,
              ),
            ),
          ),
        );
        context.go(ElectionsRoutes.receipt(electionId));
      }
    });

    return PopScope(
      canPop: !isBusy,
      child: Scaffold(
        appBar: VoteChainAppBar(
          showBack: !isBusy,
          centerTitle: isBusy
              ? context.l10n.confirmRecordingTitle
              : context.l10n.confirmTitle,
        ),
        body: isBusy
            ? const RecordingVoteView()
            : ref.watch(electionDetailProvider(electionId)).when(
                  loading: () => const VoteChainLoadingView(),
                  error: (error, _) => VoteChainMessageView.error(
                    message: error.toString(),
                    onAction: () =>
                        ref.invalidate(electionDetailProvider(electionId)),
                  ),
                  data: (election) {
                    if (!election.canVote) {
                      return BallotUnavailableView(election: election);
                    }
                    final candidate = election.candidateById(candidateId);
                    if (candidate == null) {
                      return VoteChainMessageView(
                        title: context.l10n.candidateMissingTitle,
                        message: context.l10n.confirmMissingBody,
                        actionLabel: context.l10n.confirmChangeSelection,
                        onAction: () => context.pop(),
                      );
                    }
                    return _ConfirmBody(
                      election: election,
                      candidate: candidate,
                      errorMessage: submission.errorMessage,
                      onConfirm: () => ref
                          .read(submissionProvider.notifier)
                          .submit(candidate.id),
                      onChangeSelection: () => context.pop(),
                    );
                  },
                ),
      ),
    );
  }
}

class _ConfirmBody extends StatelessWidget {
  const _ConfirmBody({
    required this.election,
    required this.candidate,
    required this.errorMessage,
    required this.onConfirm,
    required this.onChangeSelection,
  });

  final Election election;
  final Candidate candidate;
  final String? errorMessage;
  final VoidCallback onConfirm;
  final VoidCallback onChangeSelection;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.lg,
        AppSpacing.screenHorizontal,
        AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        VoteChainSurfaceCard(
          child: Column(
            children: [
              if (CandidateSymbolTile.hasImage(candidate.symbolImage))
                CandidateSymbolTile(
                  dataUri: candidate.symbolImage,
                  size: 120,
                  semanticLabel: candidate.symbol,
                )
              else
                VoteChainInitialsAvatar(
                  initials: candidate.initials,
                  size: 104,
                  ringColor: AppColors.primaryDisplay,
                ),
              const SizedBox(height: AppSpacing.md),
              ContentText(
                candidate.name,
                textAlign: TextAlign.center,
                style: textTheme.displayMedium,
              ),
              if (candidate.party != null) ...[
                const SizedBox(height: AppSpacing.xs),
                ContentText(
                  candidate.party!.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryDisplay,
                    letterSpacing: context.tracking(1),
                  ),
                ),
              ],
              if (candidate.symbol != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.candidateSymbol(
                    String.fromCharCodes(
                      [0x2066, ...candidate.symbol!.codeUnits, 0x2069],
                    ),
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    AppIcons.accountBalance,
                    color: AppColors.primaryDisplay,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: ContentText(
                      election.title,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _ImportantNotice(),
        const SizedBox(height: AppSpacing.lg),
        if (errorMessage != null) ...[
          Center(child: VoteChainFormError(message: errorMessage!)),
          const SizedBox(height: AppSpacing.md),
        ],
        VoteChainPrimaryButton(
            label: context.l10n.confirmButton, onPressed: onConfirm),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        VoteChainSecondaryButton(
          label: context.l10n.confirmChangeSelection,
          onPressed: onChangeSelection,
        ),
      ],
    );
  }
}

class _ImportantNotice extends StatelessWidget {
  const _ImportantNotice();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.15),
              borderRadius: AppRadius.defaultBorder,
            ),
            child: const Icon(AppIcons.gavel, color: AppColors.warning),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.confirmImportant,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.confirmWarning,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
