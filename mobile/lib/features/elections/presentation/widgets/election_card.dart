import 'package:flutter/material.dart';

import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/election.dart';
import '../formatters/election_formatters.dart';
import 'election_badges.dart';

/// Election summary card — Stitch "Available Elections" list item.
class ElectionCard extends StatelessWidget {
  const ElectionCard({
    super.key,
    required this.election,
    required this.now,
    required this.onOpenDetails,
    required this.onViewReceipt,
    required this.onViewResults,
  });

  final Election election;
  final DateTime now;
  final VoidCallback onOpenDetails;
  final VoidCallback onViewReceipt;
  final VoidCallback onViewResults;

  IconData get _timingIcon {
    switch (election.phase) {
      case ElectionPhase.active:
        return AppIcons.timer;
      case ElectionPhase.upcoming:
        return AppIcons.calendar;
      case ElectionPhase.ended:
      case ElectionPhase.closed:
        return AppIcons.checkCircle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = ElectionPhaseBadge.colorFor(election.phase);

    return VoteChainSurfaceCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpenDetails,
          borderRadius: AppRadius.cardBorder,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPaddingMax),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ElectionPhaseBadge(phase: election.phase),
                    const Spacer(),
                    if (election.hasVoted) const VotedBadge(),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                Text(election.title, style: textTheme.headlineMedium),
                if (election.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    election.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                Row(
                  children: [
                    Icon(_timingIcon, size: AppSpacing.lg - 4, color: accent),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        ElectionFormatters.timing(election, now),
                        style: textTheme.labelLarge?.copyWith(color: accent),
                      ),
                    ),
                    Text(
                      '${election.candidates.length} '
                      '${election.candidates.length == 1 ? 'candidate' : 'candidates'}',
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildAction(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAction() {
    switch (election.primaryAction) {
      case ElectionAction.vote:
        return VoteChainPrimaryButton(
          label: 'View Details & Vote',
          onPressed: onOpenDetails,
        );
      case ElectionAction.viewReceipt:
        final receipt = VoteChainSecondaryButton(
          label: 'View Receipt',
          icon: AppIcons.receiptLong,
          onPressed: onViewReceipt,
        );
        if (!election.resultsAvailable) return receipt;

        // A voter can also read the results once voting is over.
        return Column(
          children: [
            receipt,
            const SizedBox(height: AppSpacing.sm),
            VoteChainSecondaryButton(
              label: 'View Results',
              icon: AppIcons.barChart,
              onPressed: onViewResults,
            ),
          ],
        );
      case ElectionAction.awaitingStart:
        return VoteChainSecondaryButton(
          label: 'Starts ${ElectionFormatters.dateTime(election.startDate)}',
          onPressed: null,
        );
      case ElectionAction.viewResults:
        return VoteChainSecondaryButton(
          label: 'View Results',
          icon: AppIcons.barChart,
          onPressed: onViewResults,
        );
    }
  }
}
