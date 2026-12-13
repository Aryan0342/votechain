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

/// The first screen a signed-out visitor sees: what VoteChain is, how it works
/// and why the vote can be trusted, with the two ways in (create an account,
/// sign in) always one tap away.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  static const _maxWidth = 520.0;

  @override
  Widget build(BuildContext context) {
    final urdu = AppTypography.isUrdu(Localizations.localeOf(context));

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
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal + 4,
                    AppSpacing.sm,
                    AppSpacing.screenHorizontal + 4,
                    AppSpacing.xl,
                  ),
                  children: [
                    const _TopBar(),
                    const SizedBox(height: AppSpacing.lg),
                    _Hero(urdu: urdu),
                    const SizedBox(height: AppSpacing.xl),
                    const _ReceiptPreview(),
                    const SizedBox(height: AppSpacing.lg),
                    const _TrustStrip(),
                    const SizedBox(height: 44),
                    _SectionTitle(context.l10n.landingHowTitle),
                    const SizedBox(height: AppSpacing.lg),
                    _Steps(urdu: urdu),
                    const SizedBox(height: 44),
                    _SectionTitle(context.l10n.landingWhyTitle),
                    const SizedBox(height: AppSpacing.lg),
                    _Features(urdu: urdu),
                    const SizedBox(height: 36),
                    _CandidateCard(urdu: urdu),
                    const SizedBox(height: 36),
                    const _FinalCta(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      context.l10n.landingFooter,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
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
              const Icon(
                Icons.shield_rounded,
                size: 16,
                color: AppColors.primaryDisplay,
              ),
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
        SizedBox(height: urdu ? 10 : 14),
        Text(
          l10n.landingSubtitle,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.onSurfaceVariant,
            height: urdu ? 2.0 : 1.55,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        VoteChainPrimaryButton(
          label: l10n.landingCreateAccount,
          icon: AppIcons.arrowForward,
          onPressed: () => context.go(AuthRoutes.register),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        VoteChainSecondaryButton(
          label: l10n.landingSignIn,
          onPressed: () => context.go(AuthRoutes.login),
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 450.ms)
        .slideY(begin: 0.06, curve: Curves.easeOutCubic);
  }
}

/// A made-up receipt that shows what the voter gets after voting. The hash is
/// illustrative, drawn in code so the page needs no images and works offline.
class _ReceiptPreview extends StatelessWidget {
  const _ReceiptPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primaryDisplay.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDisplay.withValues(alpha: 0.10),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainer,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.onPrimaryContainer,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.landingReceiptTitle, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      l10n.landingReceiptSub,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.link_rounded,
                  size: 18,
                  color: AppColors.brandTertiary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '0x4f2a9b…c81e90d3',
                      style: GoogleFonts.robotoMono(
                        fontSize: 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate(delay: 250.ms)
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.1, curve: Curves.easeOutCubic);
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.verified_user_rounded, l10n.landingTrust1),
      (Icons.how_to_vote_rounded, l10n.landingTrust2),
      (Icons.receipt_long_rounded, l10n.landingTrust3),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Expanded(
            child: Column(
              children: [
                Icon(item.$1, size: 22, color: AppColors.primaryDisplay),
                const SizedBox(height: 6),
                Text(
                  item.$2,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.urdu});

  final bool urdu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (l10n.landingStep1Title, l10n.landingStep1Body),
      (l10n.landingStep2Title, l10n.landingStep2Body),
      (l10n.landingStep3Title, l10n.landingStep3Body),
      (l10n.landingStep4Title, l10n.landingStep4Body),
    ];
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 40,
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryDisplay.withValues(alpha: 0.12),
                          border: Border.all(
                            color:
                                AppColors.primaryDisplay.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDisplay,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color:
                                AppColors.primaryDisplay.withValues(alpha: 0.2),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? AppSpacing.lg : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: urdu ? 0 : 6),
                          child: Text(
                            steps[i].$1,
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          steps[i].$2,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            height: urdu ? 2.0 : 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Features extends StatelessWidget {
  const _Features({required this.urdu});

  final bool urdu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final features = [
      (Icons.badge_rounded, l10n.landingFeature1Title, l10n.landingFeature1Body),
      (Icons.link_rounded, l10n.landingFeature2Title, l10n.landingFeature2Body),
      (
        Icons.visibility_off_rounded,
        l10n.landingFeature3Title,
        l10n.landingFeature3Body
      ),
      (Icons.translate_rounded, l10n.landingFeature4Title, l10n.landingFeature4Body),
    ];
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        for (final feature in features) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDisplay.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  child: Icon(
                    feature.$1,
                    color: AppColors.primaryDisplay,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(feature.$2, style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        feature.$3,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          height: urdu ? 2.0 : 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (feature != features.last) const SizedBox(height: AppSpacing.sm + 2),
        ],
      ],
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.urdu});

  final bool urdu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.brandSecondary.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign_rounded, color: AppColors.brandTertiary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l10n.landingCandidateTitle, style: textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.landingCandidateBody,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
              height: urdu ? 2.0 : 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.go(AuthRoutes.login),
              icon: const Icon(Icons.login_rounded, size: 20),
              label: Text(l10n.landingCandidateSignIn),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brandTertiary,
                minimumSize: const Size(0, 44),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinalCta extends StatelessWidget {
  const _FinalCta();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDisplay.withValues(alpha: 0.18),
            AppColors.brandSecondary.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(
          color: AppColors.primaryDisplay.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.landingFinalTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          VoteChainPrimaryButton(
            label: l10n.landingCreateAccount,
            icon: AppIcons.arrowForward,
            onPressed: () => context.go(AuthRoutes.register),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.go(AuthRoutes.login),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              minimumSize: const Size(double.infinity, 44),
            ),
            child: Text(l10n.landingSignIn),
          ),
        ],
      ),
    );
  }
}
