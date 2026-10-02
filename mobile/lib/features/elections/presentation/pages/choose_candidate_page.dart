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

/// Ballot — pick exactly one candidate, then continue to review.
class ChooseCandidatePage extends ConsumerWidget {
  const ChooseCandidatePage({super.key, required this.electionId});

  final String electionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final election = ref.watch(electionDetailProvider(electionId));
    final selectedId = ref.watch(ballotSelectionProvider(electionId));

    return Scaffold(
      appBar: const VoteChainAppBar(showBack: true, centerTitle: 'Ballot'),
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
                    label: 'Continue',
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
        Text('Choose Your Candidate', style: textTheme.displayMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Select one candidate to continue.',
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
        title: 'You have already voted',
        message: 'Your ballot for this election has been recorded.',
        icon: AppIcons.checkCircle,
        iconColor: AppColors.primaryDisplay,
        actionLabel: 'View Receipt',
        onAction: () => context.go(ElectionsRoutes.receipt(election.id)),
      );
    }
    return VoteChainMessageView(
      title: 'Voting is not open',
      message: 'This election is not accepting votes right now.',
      icon: AppIcons.pending,
      iconColor: AppColors.warning,
      actionLabel: 'Back to election',
      onAction: () => context.go(ElectionsRoutes.details(election.id)),
    );
  }
}
