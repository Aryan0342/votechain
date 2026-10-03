// Stitch: VoteChain Splash Screen (c86c1acf)

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_background.dart';
import '../../../../shared/widgets/votechain_fill_scroll.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../verification/presentation/verification_restore_navigation.dart';
import '../auth_routes.dart';
import '../providers/app_bootstrap_provider.dart';
import '../providers/auth_controllers.dart';

/// How long the brand moment lasts at least, so the logo is not just a flash
/// on a fast phone. The real start-up work runs alongside it, never after it.
const _minimumSplash = Duration(milliseconds: 1500);

/// Splash screen: the animated logo while the app restores the saved language
/// and session, then routes to language, onboarding, login or the home screen.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  /// Becomes true when start-up takes unusually long, so the voter is told.
  bool _slow = false;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _slow = true);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _runBootstrap());
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  Future<void> _runBootstrap() async {
    ref.read(hasCompletedSplashProvider.notifier).state = false;

    await Future.wait([
      ref.read(splashControllerProvider.notifier).initialize(),
      Future<void>.delayed(_minimumSplash),
      _preloadUrduFont(),
    ]);
    if (!mounted) return;

    ref.read(hasCompletedSplashProvider.notifier).state = true;

    final splashState = ref.read(splashControllerProvider);
    final router = GoRouter.of(context);

    switch (splashState.status) {
      case SplashStatus.navigateAuthenticated:
        final user = splashState.user;
        if (user != null) {
          await navigateWithVerificationRestore(ref, router, user);
          return;
        }
        context.go(AuthRoutes.login);
      case SplashStatus.navigateLanguage:
        context.go(AuthRoutes.language);
      case SplashStatus.navigateOnboarding:
        context.go(AuthRoutes.onboarding);
      case SplashStatus.navigateLogin:
      case SplashStatus.loading:
        context.go(AuthRoutes.login);
    }
  }

  /// Fetches the Urdu font during the splash so the language screen shows
  /// Nastaliq straight away instead of switching to it a moment later. If the
  /// phone is offline this just gives up after a few seconds.
  Future<void> _preloadUrduFont() async {
    try {
      await GoogleFonts.pendingFonts([
        GoogleFonts.notoNastaliqUrdu(),
        GoogleFonts.notoNastaliqUrdu(fontWeight: FontWeight.w600),
        GoogleFonts.notoNastaliqUrdu(fontWeight: FontWeight.w700),
      ]).timeout(const Duration(milliseconds: 2500));
    } catch (_) {
      // Fonts are a nicety here; the app works without them.
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.brandNeutral,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VoteChainAtmosphericGlow(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              child: VoteChainFillScroll(
                child: Column(
                  children: [
                    const Spacer(flex: 5),
                    const _AnimatedLogo(),
                    const SizedBox(height: 28),
                    // The brand name is a wordmark: it stays "VoteChain" in
                    // every language.
                    Text(
                      'VoteChain',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDisplay,
                        letterSpacing: -0.4,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 350.ms, duration: 500.ms)
                        .slideY(begin: 0.25, curve: Curves.easeOutCubic),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Padding(
                        // Nastaliq reaches above and below its line: keep room.
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          context.l10n.splashTagline,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 650.ms, duration: 500.ms),
                    const Spacer(flex: 6),
                    const _SplashProgress(),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        _slow
                            ? context.l10n.splashSlow
                            : context.l10n.splashStatus,
                        key: ValueKey(_slow),
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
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

/// Shield that pops in and then breathes with a soft emerald glow. Drawn in
/// code, so the splash needs no internet and no image files.
class _AnimatedLogo extends StatelessWidget {
  const _AnimatedLogo();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDisplay.withValues(alpha: 0.10),
                blurRadius: 70,
                spreadRadius: 10,
              ),
            ],
          ),
        )
            .animate(onPlay: (controller) => controller.repeat(reverse: true))
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.04, 1.04),
              duration: 2000.ms,
              curve: Curves.easeInOut,
            ),
        Container(
          width: 124,
          height: 124,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceContainer,
            border: Border.all(
              color: AppColors.primaryDisplay.withValues(alpha: 0.6),
              width: 1.5,
            ),
          ),
          child: const Icon(
            AppIcons.shield,
            size: 56,
            color: AppColors.primaryDisplay,
          ),
        ).animate().fadeIn(duration: 450.ms).scale(
              begin: const Offset(0.6, 0.6),
              duration: 650.ms,
              curve: Curves.easeOutBack,
            ),
        const Icon(Icons.check_rounded,
                size: 34, color: AppColors.primaryDisplay)
            .animate()
            .fadeIn(delay: 500.ms, duration: 350.ms)
            .scale(
              begin: const Offset(0.3, 0.3),
              delay: 500.ms,
              duration: 450.ms,
              curve: Curves.easeOutBack,
            ),
      ],
    );
  }
}

/// Thin indeterminate progress line under the logo.
class _SplashProgress extends StatelessWidget {
  const _SplashProgress();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: SizedBox(
        width: 176,
        height: 3,
        child: LinearProgressIndicator(
          backgroundColor: AppColors.primaryDisplay.withValues(alpha: 0.15),
          valueColor: const AlwaysStoppedAnimation(AppColors.primaryDisplay),
        ),
      ),
    );
  }
}
