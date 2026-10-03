// Stitch: election-details.png

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/election.dart';
import '../elections_routes.dart';
import '../formatters/election_formatters.dart';
import '../providers/election_providers.dart';
import '../widgets/election_badges.dart';
import '../widgets/election_bottom_bar.dart';

/// Election Details — overview, timeline, candidates and primary action.
class ElectionDetailsPage extends ConsumerWidget {
  const ElectionDetailsPage({super.key, required this.electionId});

  final String electionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final election = ref.watch(electionDetailProvider(electionId));

    return Scaffold(
      appBar: const VoteChainAppBar(
        showBack: true,
        centerTitle: 'Election Details',
      ),
      body: election.when(
        loading: () => const VoteChainLoadingView(),
        error: (error, _) => VoteChainMessageView.error(
          message: error.toString(),
          onAction: () => ref.invalidate(electionDetailProvider(electionId)),
        ),
        data: (data) => RefreshIndicator(
          color: AppColors.primaryDisplay,
          onRefresh: () => ref.refresh(
            electionDetailProvider(electionId).future,
          ),
          child: _DetailsBody(election: data),
        ),
      ),
      bottomNavigationBar: election.maybeWhen(
        data: (data) => _DetailsAction(election: data),
        orElse: () => null,
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({required this.election});

  final Election election;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final phaseColor = ElectionPhaseBadge.colorFor(election.phase);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ElectionPhaseBadge(
              phase: election.phase,
              label: election.isActive ? 'Live Election' : null,
            ),
            if (election.hasVoted) const VotedBadge(),
          ],
        ),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        Text(election.title, style: textTheme.displayMedium),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: AppIcons.groups,
                label: 'Total Candidates',
                value: '${election.candidates.length}',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatTile(
                icon: AppIcons.verifiedUser,
                label: 'Status',
                value: ElectionFormatters.phaseLabel(election.phase),
                valueColor: phaseColor,
              ),
            ),
          ],
        ),
        if (election.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          const VoteChainSectionTitle(title: 'About this Election'),
          const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          Text(
            election.description,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        const VoteChainSectionTitle(title: 'Voting Timeline'),
        const SizedBox(height: AppSpacing.md),
        _TimelineRow(
          label: 'Voting Starts',
          value: ElectionFormatters.dateTime(election.startDate),
          highlighted: election.phase == ElectionPhase.active,
        ),
        _TimelineRow(
          label: 'Voting Ends',
          value: ElectionFormatters.dateTime(election.endDate),
          highlighted: election.phase.isFinished,
        ),
        const SizedBox(height: AppSpacing.xl),
        const VoteChainSectionTitle(title: 'Candidates'),
        const SizedBox(height: AppSpacing.md),
        if (election.candidates.isEmpty)
          Text(
            'No candidates have been added yet.',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          )
        else
          VoteChainSurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                for (var i = 0; i < election.candidates.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    leading: VoteChainInitialsAvatar(
                      initials: election.candidates[i].initials,
                      size: 40,
                    ),
                    title: Text(
                      election.candidates[i].name,
                      style: textTheme.titleMedium,
                    ),
                    subtitle: election.candidates[i].party == null
                        ? null
                        : Text(
                            election.candidates[i].party!,
                            style: textTheme.labelMedium,
                          ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        const VoteChainSectionTitle(title: 'Election Rules'),
        const SizedBox(height: AppSpacing.md),
        const VoteChainSurfaceCard(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              _RuleRow(
                icon: AppIcons.checkCircle,
                title: 'One vote per voter',
                body: 'Each verified voter can cast exactly one ballot. '
                    'A vote cannot be changed once submitted.',
              ),
              SizedBox(height: AppSpacing.md),
              _RuleRow(
                icon: AppIcons.receiptLong,
                title: 'Verifiable on the blockchain',
                body: 'Every vote is recorded on the Ethereum blockchain and '
                    'your receipt links to the transaction on Etherscan.',
              ),
              SizedBox(height: AppSpacing.md),
              _RuleRow(
                icon: AppIcons.barChart,
                title: 'Results after voting closes',
                body: 'Results are published once the voting period ends.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _DetailsAction extends StatelessWidget {
  const _DetailsAction({required this.election});

  final Election election;

  @override
  Widget build(BuildContext context) {
    final List<Widget> actions;
    switch (election.primaryAction) {
      case ElectionAction.vote:
        actions = [VoteChainPrimaryButton(
          label: 'Cast Your Vote',
          icon: AppIcons.howToVote,
          onPressed: election.candidates.isEmpty
              ? null
              : () => context.go(ElectionsRoutes.ballot(election.id)),
        )];
      case ElectionAction.viewReceipt:
        actions = [
          VoteChainSecondaryButton(
            label: 'View Receipt',
            icon: AppIcons.receiptLong,
            onPressed: () => context.go(ElectionsRoutes.receipt(election.id)),
          ),
          if (election.resultsAvailable)
            VoteChainSecondaryButton(
              label: 'View Results',
              icon: AppIcons.barChart,
              onPressed: () => context.go(ElectionsRoutes.results(election.id)),
            ),
        ];
      case ElectionAction.awaitingStart:
        actions = [
          VoteChainSecondaryButton(
            label: 'Voting starts '
                '${ElectionFormatters.dateTime(election.startDate)}',
            onPressed: null,
          ),
        ];
      case ElectionAction.viewResults:
        actions = [
          VoteChainSecondaryButton(
            label: 'View Results',
            icon: AppIcons.barChart,
            onPressed: () => context.go(ElectionsRoutes.results(election.id)),
          ),
        ];
    }
    return ElectionBottomBar(children: actions);
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryDisplay),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: textTheme.labelSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.value,
    required this.highlighted,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color =
        highlighted ? AppColors.primaryDisplay : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Icon(
              highlighted
                  ? AppIcons.radioChecked
                  : AppIcons.radioUnchecked,
              size: AppSpacing.md + 2,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    color: highlighted
                        ? AppColors.primaryDisplay
                        : AppColors.onSurface,
                  ),
                ),
                Text(value, style: textTheme.labelMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryDisplay, size: AppSpacing.lg - 4),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs / 2),
              Text(body, style: textTheme.labelMedium),
            ],
          ),
        ),
      ],
    );
  }
}
