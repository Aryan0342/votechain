// Stitch: choose-candidate.png

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/election.dart';
import '../elections_routes.dart';
import '../providers/election_providers.dart';
import '../widgets/candidate_card.dart';
import '../widgets/election_bottom_bar.dart';
import '../../../../l10n/l10n.dart';

/// Ballot — pick exactly one candidate, then continue to review.
class ChooseCandidatePage extends ConsumerWidget {
  const ChooseCandidatePage({super.key, required this.electionId});

  final String electionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final election = ref.watch(electionDetailProvider(electionId));
    final selectedId = ref.watch(ballotSelectionProvider(electionId));

    return Scaffold(
      appBar: VoteChainAppBar(
          showBack: true, centerTitle: context.l10n.ballotTitle),
      body: election.when(
        loading: () => const VoteChainLoadingView(),
        error: (error, _) => VoteChainMessageView.error(
          message: error.toString(),
          onAction: () => ref.invalidate(electionDetailProvider(electionId)),
        ),
        data: (data) {
          if (!data.canVote) return BallotUnavailableView(election: data);
          return _BallotList(election: data, selectedId: selectedId);
        },
      ),
      bottomNavigationBar: election.maybeWhen(
        data: (data) => data.canVote
            ? ElectionBottomBar(
                children: [
                  VoteChainPrimaryButton(
                    label: context.l10n.commonContinue,
                    icon: AppIcons.arrowForward,
                    onPressed: selectedId == null ||
                            data.candidateById(selectedId) == null
                        ? null
                        : () => context.go(
                              ElectionsRoutes.confirm(electionId, selectedId),
                            ),
                  ),
                ],
              )
            : null,
        orElse: () => null,
      ),
    );
  }
}

class _BallotList extends ConsumerWidget {
  const _BallotList({required this.election, required this.selectedId});

  final Election election;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      children: [
        Text(context.l10n.ballotChoose, style: textTheme.displayMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(
          context.l10n.ballotSelectOne,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final candidate in election.candidates) ...[
          CandidateCard(
            key: ValueKey(candidate.id),
            candidate: candidate,
            electionTitle: election.title,
            selected: candidate.id == selectedId,
            onSelect: () => ref
                .read(ballotSelectionProvider(election.id).notifier)
                .state = candidate.id,
            onViewProfile: () => context.go(
              ElectionsRoutes.candidate(election.id, candidate.id),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}

/// Shown when a ballot cannot be cast (already voted / voting not open).
class BallotUnavailableView extends StatelessWidget {
  const BallotUnavailableView({super.key, required this.election});

  final Election election;

  @override
  Widget build(BuildContext context) {
    if (election.hasVoted) {
      return VoteChainMessageView(
        title: context.l10n.ballotAlreadyVotedTitle,
        message: context.l10n.ballotAlreadyVotedBody,
        icon: AppIcons.checkCircle,
        iconColor: AppColors.primaryDisplay,
        actionLabel: context.l10n.actionViewReceipt,
        onAction: () => context.go(ElectionsRoutes.receipt(election.id)),
      );
    }
    if (!election.eligible) {
      return VoteChainMessageView(
        title: context.l10n.ballotNotEligibleTitle,
        message: context.l10n.ballotNotEligibleBody,
        icon: AppIcons.verifiedUser,
        iconColor: AppColors.warning,
        actionLabel: context.l10n.ballotBackToElection,
        onAction: () => context.go(ElectionsRoutes.details(election.id)),
      );
    }
    return VoteChainMessageView(
      title: context.l10n.ballotNotOpenTitle,
      message: context.l10n.ballotNotOpenBody,
      icon: AppIcons.pending,
      iconColor: AppColors.warning,
      actionLabel: context.l10n.ballotBackToElection,
      onAction: () => context.go(ElectionsRoutes.details(election.id)),
    );
  }
}
