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
                          const _FeatureGrid(),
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
          l10n.landingHeadline2,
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
          l10n.landingSubtitle2,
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
      (Icons.verified_rounded, l10n.landingStep4Title),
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
            l10n.landingHowTitle2,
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

/// The six things VoteChain gives you, as small boxes with an icon each.
class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.link_rounded, l10n.landingBox1Title, l10n.landingBox1Body),
      (Icons.lock_rounded, l10n.landingBox2Title, l10n.landingBox2Body),
      (Icons.public_rounded, l10n.landingBox3Title, l10n.landingBox3Body),
      (Icons.fact_check_rounded, l10n.landingBox4Title, l10n.landingBox4Body),
      (Icons.bolt_rounded, l10n.landingBox5Title, l10n.landingBox5Body),
      (
        Icons.verified_user_rounded,
        l10n.landingBox6Title,
        l10n.landingBox6Body
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: i + 2 < items.length ? 10 : 0),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _FeatureBox(items[i])),
                  const SizedBox(width: 10),
                  Expanded(child: _FeatureBox(items[i + 1])),
                ],
              ),
            ),
          ),
      ],
    )
        .animate(delay: 100.ms)
        .fadeIn(duration: 450.ms)
        .slideY(begin: 0.05, curve: Curves.easeOutCubic);
  }
}

class _FeatureBox extends StatelessWidget {
  const _FeatureBox(this.item);

  final (IconData, String, String) item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.primaryDisplay.withValues(alpha: 0.14),
            ),
            child: Icon(item.$1, size: 22, color: AppColors.primaryDisplay),
          ),
          const SizedBox(height: 10),
          Text(
            item.$2,
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.$3,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
