import '../../../../shared/widgets/votechain_content_text.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../shared/widgets/votechain_text_button.dart';
import 'candidate_symbol_tile.dart';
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
    final hasSymbolImage = CandidateSymbolTile.hasImage(candidate.symbolImage);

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
          color: selected
              ? Color.alphaBlend(
                  AppColors.primaryDisplay.withValues(alpha: 0.06),
                  AppColors.surfaceContainer,
                )
              : AppColors.surfaceContainer,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(
            color: selected ? AppColors.primaryDisplay : AppColors.borderSubtle,
            width: selected ? 1.5 : layout.borderWidth,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              // A short "thud" as the stamp lands.
              if (!selected) HapticFeedback.mediumImpact();
              onSelect();
            },
            borderRadius: AppRadius.cardBorder,
            child: Stack(
              children: [
                Padding(
                  // Room under the content for the stamp (always reserved, so the
                  // card does not jump when it is selected).
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.cardPaddingMax,
                    AppSpacing.cardPaddingMax,
                    AppSpacing.cardPaddingMax,
                    hasSymbolImage ? 56 : AppSpacing.cardPaddingMax,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasSymbolImage)
                        // As on a paper ballot (and in the design mockup): the
                        // symbol on the start side with "View profile" under it;
                        // name, party, symbol name and slogan beside it.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CandidateSymbolTile(
                                  dataUri: candidate.symbolImage,
                                  size: 88,
                                  semanticLabel: candidate.symbol == null
                                      ? context.l10n.candidateSymbolTitle
                                      : context.l10n.candidateSymbol(
                                          candidate.symbol!,
                                        ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                VoteChainTextButton(
                                  label: context.l10n.candidateViewProfile,
                                  icon: AppIcons.arrowForward,
                                  compact: true,
                                  onPressed: onViewProfile,
                                ),
                              ],
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ContentText(
                                    candidate.name,
                                    style: textTheme.headlineMedium,
                                  ),
                                  if (candidate.party != null)
                                    ContentText(
                                      candidate.party!.toUpperCase(),
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColors.primaryDisplay,
                                        letterSpacing: context.tracking(1),
                                      ),
                                    ),
                                  if (candidate.symbol != null) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      context.l10n.candidateSymbol(
                                        '\u2066${candidate.symbol!}\u2069',
                                      ),
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                  if (manifesto != null) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    ContentText(
                                      '"$manifesto"',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              selected
                                  ? AppIcons.radioChecked
                                  : AppIcons.radioUnchecked,
                              color: selected
                                  ? AppColors.primaryDisplay
                                  : AppColors.textSecondary,
                            ),
                          ],
                        )
                      else ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            VoteChainInitialsAvatar(
                              initials: candidate.initials,
                              size: 56,
                              showCheck: selected,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ContentText(
                                    candidate.name,
                                    style: textTheme.headlineMedium,
                                  ),
                                  if (candidate.party != null)
                                    ContentText(
                                      candidate.party!.toUpperCase(),
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColors.primaryDisplay,
                                        letterSpacing: context.tracking(1),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              selected
                                  ? AppIcons.radioChecked
                                  : AppIcons.radioUnchecked,
                              color: selected
                                  ? AppColors.primaryDisplay
                                  : AppColors.textSecondary,
                            ),
                          ],
                        ),
                        if (candidate.symbol != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            context.l10n.candidateSymbol(
                              '\u2066${candidate.symbol!}\u2069',
                            ),
                            style: textTheme.labelMedium,
                          ),
                        ],
                      ],
                      if (!hasSymbolImage) ...[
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
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            VoteChainTextButton(
                              label: context.l10n.candidateViewProfile,
                              icon: AppIcons.arrowForward,
                              compact: true,
                              onPressed: onViewProfile,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                PositionedDirectional(
                  // In the free corner, clear of the text and the symbol.
                  end: hasSymbolImage ? AppSpacing.sm : AppSpacing.md,
                  bottom: hasSymbolImage ? AppSpacing.sm : AppSpacing.lg,
                  child: IgnorePointer(
                    child: Transform.scale(
                      scale: hasSymbolImage ? 0.72 : 1,
                      alignment: AlignmentDirectional.bottomEnd,
                      child: _VoteStamp(visible: selected),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rubber-stamp "VOTE" mark: two ink rings, a tick and the word, tilted a
/// little. It drops in large and settles with a bounce, like a real stamp.
class _VoteStamp extends StatelessWidget {
  const _VoteStamp({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final urdu = AppTypography.isUrdu(Localizations.localeOf(context));
    const ink = AppColors.primaryDisplay;
    final label = context.l10n.ballotStamp;

    final word = urdu
        ? GoogleFonts.notoNastaliqUrdu(
            fontSize: 20,
            height: 1.5,
            fontWeight: FontWeight.w700,
            color: ink,
          )
        : GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
            color: ink,
          );

    final stamp = Transform.rotate(
      angle: -12 * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ink.withValues(alpha: 0.9), width: 2.5),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: ink.withValues(alpha: 0.9), width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_rounded, size: 22, color: ink),
              const SizedBox(width: 6),
              Text(label, style: word),
            ],
          ),
        ),
      ),
    );

    // The stamp is always in the tree so it can animate both in and out.
    return stamp
        .animate(target: visible ? 1 : 0)
        .fade(begin: 0, end: 0.92, duration: 120.ms)
        .scale(
          begin: const Offset(2.2, 2.2),
          end: const Offset(1, 1),
          duration: 320.ms,
          curve: Curves.easeOutBack,
        );
  }
}
