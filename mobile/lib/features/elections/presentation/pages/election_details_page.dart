// Stitch: election-details.png

import '../../../../shared/widgets/votechain_content_text.dart';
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
import '../widgets/candidate_symbol_tile.dart';
import '../widgets/election_badges.dart';
import '../widgets/election_bottom_bar.dart';
import '../../../../l10n/l10n.dart';

/// Election Details — overview, timeline, candidates and primary action.
class ElectionDetailsPage extends ConsumerWidget {
  const ElectionDetailsPage({super.key, required this.electionId});

  final String electionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final election = ref.watch(electionDetailProvider(electionId));

    return Scaffold(
      appBar: VoteChainAppBar(
        showBack: true,
        centerTitle: context.l10n.detailsTitle,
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
              label: election.isActive ? context.l10n.detailsLive : null,
            ),
            if (election.hasVoted) const VotedBadge(),
          ],
        ),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        ContentText(election.title, style: textTheme.displayMedium),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: AppIcons.groups,
                label: context.l10n.detailsTotalCandidates,
                value: '${election.candidates.length}',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatTile(
                icon: AppIcons.verifiedUser,
                label: context.l10n.detailsStatus,
                value:
                    ElectionFormatters.phaseLabel(context.l10n, election.phase),
                valueColor: phaseColor,
              ),
            ),
          ],
        ),
        if (election.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          VoteChainSectionTitle(title: context.l10n.detailsAbout),
          const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          ContentText(
            election.description,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        VoteChainSectionTitle(title: context.l10n.detailsTimeline),
        const SizedBox(height: AppSpacing.md),
        _TimelineRow(
          label: context.l10n.detailsStarts,
          value: ElectionFormatters.dateTime(election.startDate),
          highlighted: election.phase == ElectionPhase.active,
        ),
        _TimelineRow(
          label: context.l10n.detailsEnds,
          value: ElectionFormatters.dateTime(election.endDate),
          highlighted: election.phase.isFinished,
        ),
        const SizedBox(height: AppSpacing.xl),
        VoteChainSectionTitle(title: context.l10n.detailsCandidates),
        const SizedBox(height: AppSpacing.md),
        if (election.candidates.isEmpty)
          Text(
            context.l10n.detailsNoCandidates,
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
                    leading: CandidateSymbolTile.hasImage(
                      election.candidates[i].symbolImage,
                    )
                        ? CandidateSymbolTile(
                            dataUri: election.candidates[i].symbolImage,
                            size: 48,
                            semanticLabel: election.candidates[i].symbol,
                          )
                        : VoteChainInitialsAvatar(
                            initials: election.candidates[i].initials,
                            size: 40,
                          ),
                    title: ContentText(
                      election.candidates[i].name,
                      style: textTheme.titleMedium,
                    ),
                    subtitle: election.candidates[i].party == null
                        ? null
                        : ContentText(
                            election.candidates[i].party!,
                            style: textTheme.labelMedium,
                          ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        VoteChainSectionTitle(title: context.l10n.detailsRules),
        const SizedBox(height: AppSpacing.md),
        VoteChainSurfaceCard(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              _RuleRow(
                icon: AppIcons.checkCircle,
                title: context.l10n.rule1Title,
                body: context.l10n.rule1Body,
              ),
              SizedBox(height: AppSpacing.md),
              _RuleRow(
                icon: AppIcons.receiptLong,
                title: context.l10n.rule2Title,
                body: context.l10n.rule2Body,
              ),
              SizedBox(height: AppSpacing.md),
              _RuleRow(
                icon: AppIcons.barChart,
                title: context.l10n.rule3Title,
                body: context.l10n.rule3Body,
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
        actions = [
          VoteChainPrimaryButton(
            label: context.l10n.actionCastVote,
            icon: AppIcons.howToVote,
            onPressed: election.candidates.isEmpty
                ? null
                : () => context.go(ElectionsRoutes.ballot(election.id)),
          )
        ];
      case ElectionAction.viewReceipt:
        actions = [
          VoteChainSecondaryButton(
            label: context.l10n.actionViewReceipt,
            icon: AppIcons.receiptLong,
            onPressed: () => context.go(ElectionsRoutes.receipt(election.id)),
          ),
          if (election.resultsAvailable)
            VoteChainSecondaryButton(
              label: context.l10n.actionViewResults,
              icon: AppIcons.barChart,
              onPressed: () => context.go(ElectionsRoutes.results(election.id)),
            ),
        ];
      case ElectionAction.awaitingStart:
        actions = [
          VoteChainSecondaryButton(
            label: context.l10n.actionVotingStarts(
              ElectionFormatters.dateTime(election.startDate),
            ),
            onPressed: null,
          ),
        ];
      case ElectionAction.notEligible:
        actions = [
          VoteChainSecondaryButton(
            label: context.l10n.actionNotEligible,
            icon: AppIcons.verifiedUser,
            onPressed: null,
          ),
        ];
      case ElectionAction.viewResults:
        actions = [
          VoteChainSecondaryButton(
            label: context.l10n.actionViewResults,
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

    // Compact: icon beside a small label and the value, instead of a tall tile.
    return VoteChainSurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryDisplay),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium,
                ),
                Text(
                  value,
                  style: textTheme.titleLarge?.copyWith(color: valueColor),
                ),
              ],
            ),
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
              highlighted ? AppIcons.radioChecked : AppIcons.radioUnchecked,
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
