import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_background.dart';
import '../../../../shared/widgets/votechain_language_sheet.dart';
import '../../../../shared/widgets/votechain_logo.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_typography.dart';
import '../../../authentication/presentation/auth_routes.dart';

/// The first screen a signed-out visitor sees. One screen, one message: what
/// VoteChain is, three steps to vote, and the two ways in.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  static const _maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final urdu = AppTypography.isUrdu(Localizations.localeOf(context));
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.brandNeutral,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VoteChainAtmosphericGlow(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: Column(
                  children: [
                    // The explanation scrolls on small screens...
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal + 4,
                          AppSpacing.sm,
                          AppSpacing.screenHorizontal + 4,
                          AppSpacing.md,
                        ),
                        children: [
                          const _TopBar(),
                          const SizedBox(height: AppSpacing.xl),
                          _Hero(urdu: urdu),
                          const SizedBox(height: AppSpacing.lg),
                          const _Steps(),
                        ],
                      ),
                    ),
                    // ...while the two ways in are always on screen.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal + 4,
                        AppSpacing.sm,
                        AppSpacing.screenHorizontal + 4,
                        AppSpacing.sm,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VoteChainPrimaryButton(
                            label: l10n.landingCreateAccount,
                            icon: AppIcons.arrowForward,
                            onPressed: () => context.go(AuthRoutes.register),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          VoteChainSecondaryButton(
                            label: l10n.landingSignIn,
                            onPressed: () => context.go(AuthRoutes.login),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                context.push(AuthRoutes.candidateLogin),
                            icon: const Icon(Icons.badge_outlined, size: 18),
                            label: Text(l10n.loginAsCandidate),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const VoteChainLogo(size: 38),
        const SizedBox(width: 10),
        // The brand name is a wordmark: it stays "VoteChain" in every language.
        Text(
          'VoteChain',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDisplay,
            letterSpacing: -0.2,
          ),
        ),
        const Spacer(),
        const LanguageButton(),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.urdu});

  final bool urdu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryDisplay.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: AppColors.primaryDisplay.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shield_rounded,
                  size: 16, color: AppColors.primaryDisplay),
              const SizedBox(width: 6),
              Text(
                l10n.landingBadge,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.primaryDisplay,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.landingHeadline,
          style: urdu
              ? textTheme.headlineLarge?.copyWith(
                  color: AppColors.onSurface,
                  fontSize: 30,
                  height: 1.9,
                )
              : GoogleFonts.poppins(
                  fontSize: 34,
                  height: 1.18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                  letterSpacing: -0.6,
                ),
        ),
        SizedBox(height: urdu ? 8 : 12),
        Text(
          l10n.landingSubtitleShort,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.onSurfaceVariant,
            height: urdu ? 2.0 : 1.5,
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 450.ms)
        .slideY(begin: 0.06, curve: Curves.easeOutCubic);
  }
}

/// Three short steps, one line each: enough to understand the app at a glance.
class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final steps = [
      (Icons.badge_outlined, l10n.landingStep1Title),
      (Icons.face_retouching_natural_rounded, l10n.landingStep2Title),
      (Icons.how_to_vote_rounded, l10n.landingStep3Title),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.landingStepsShort,
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.primaryDisplay,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryDisplay.withValues(alpha: 0.14),
                    ),
                    child: Icon(steps[i].$1,
                        size: 20, color: AppColors.primaryDisplay),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      '${i + 1}.  ${steps[i].$2}',
                      style: textTheme.titleSmall
                          ?.copyWith(color: AppColors.onSurface),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    )
        .animate(delay: 150.ms)
        .fadeIn(duration: 450.ms)
        .slideY(begin: 0.06, curve: Curves.easeOutCubic);
  }
}
