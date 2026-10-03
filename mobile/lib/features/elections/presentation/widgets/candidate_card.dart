import '../../../../shared/widgets/votechain_content_text.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../theme/app_animations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_theme_extensions.dart';
import '../../domain/entities/candidate.dart';
import '../../../../l10n/l10n.dart';
import '../../../../theme/app_typography.dart';

/// Selectable ballot card — Stitch "Choose Your Candidate".
///
/// Selected state: 2px Royal Blue border, blue glow and check badge.
class CandidateCard extends StatelessWidget {
  const CandidateCard({
    super.key,
    required this.candidate,
    required this.electionTitle,
    required this.selected,
    required this.onSelect,
    required this.onViewProfile,
  });

  final Candidate candidate;
  final String electionTitle;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onViewProfile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final layout = context.appLayout;
    final manifesto = candidate.manifesto;

    return Semantics(
      selected: selected,
      button: true,
      label: selected
          ? context.l10n.candidateSelectedSemantics(candidate.name)
          : candidate.name,
      child: AnimatedContainer(
        duration: AppAnimations.cardSelection,
        curve: AppAnimations.standard,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(
            color: selected ? AppColors.brandSecondary : AppColors.borderSubtle,
            width: selected ? layout.borderWidthSelected : layout.borderWidth,
          ),
          boxShadow: selected
              ? context.appElevation.selectionGlowBlue
              : const <BoxShadow>[],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onSelect,
            borderRadius: AppRadius.cardBorder,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPaddingMax),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VoteChainInitialsAvatar(
                        initials: candidate.initials,
                        size: 64,
                        showCheck: selected,
                      ),
                      const Spacer(),
                      Icon(
                        selected
                            ? AppIcons.radioChecked
                            : AppIcons.radioUnchecked,
                        color: selected
                            ? AppColors.brandSecondary
                            : AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ContentText(candidate.name, style: textTheme.headlineMedium),
                  if (candidate.party != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    ContentText(
                      candidate.party!.toUpperCase(),
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.primaryDisplay,
                        letterSpacing: context.tracking(1),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    electionTitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  if (candidate.symbol != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.candidateSymbol(candidate.symbol!),
                      style: textTheme.labelMedium,
                    ),
                  ],
                  if (manifesto != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '"$manifesto"',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      TextButton(
                        onPressed: onViewProfile,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, AppSpacing.touchTargetMin),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(context.l10n.candidateViewProfile),
                      ),
                      const Spacer(),
                      Icon(
                        AppIcons.howToVote,
                        color: selected
                            ? AppColors.primaryDisplay
                            : AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
