import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/storage/app_preferences.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_background.dart';
import '../../../../shared/widgets/votechain_fill_scroll.dart';
import '../../../../shared/widgets/votechain_language_sheet.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../theme/app_typography.dart';
import '../../../../shared/widgets/votechain_text_button.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../authentication/presentation/auth_routes.dart';

/// Three short screens, shown once to a new voter: why the app, what the
/// verification involves, and why the vote can be trusted.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _pageCount = 3;

  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _pageCount - 1;

  Future<void> _finish(String route) async {
    await ref.read(appPreferencesProvider).saveOnboardingSeen();
    if (!mounted) return;
    context.go(route);
  }

  void _next() {
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [
      _PageData(
        icon: Icons.phone_android_rounded,
        badge: Icons.how_to_vote_rounded,
        title: l10n.onboardingTitle1,
        body: l10n.onboardingBody1,
      ),
      _PageData(
        icon: Icons.badge_rounded,
        badge: Icons.face_retouching_natural_rounded,
        title: l10n.onboardingTitle2,
        body: l10n.onboardingBody2,
      ),
      _PageData(
        icon: Icons.link_rounded,
        badge: Icons.verified_user_rounded,
        title: l10n.onboardingTitle3,
        body: l10n.onboardingBody3,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.brandNeutral,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VoteChainAtmosphericGlow(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      const LanguageButton(),
                      const Spacer(),
                      // Always there, except on the last page where the
                      // buttons below already move the voter on.
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: _isLast ? 0 : 1,
                        child: TextButton(
                          onPressed:
                              _isLast ? null : () => _finish(AuthRoutes.login),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.onSurfaceVariant,
                            // The theme's text buttons are full width; this one
                            // sits in a row.
                            minimumSize: const Size(48, 48),
                          ),
                          child: Text(l10n.commonSkip),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pageCount,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, index) => _OnboardingSlide(
                        data: pages[index], active: index == _index),
                  ),
                ),
                _Dots(count: _pageCount, index: _index),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  child: Column(
                    children: [
                      VoteChainPrimaryButton(
                        label:
                            _isLast ? l10n.commonGetStarted : l10n.commonNext,
                        icon: AppIcons.arrowForward,
                        onPressed: _isLast
                            ? () => _finish(AuthRoutes.register)
                            : _next,
                      ),
                      const SizedBox(height: 16),
                      // Keeps the layout steady; the link only matters at the
                      // end, where returning voters are looking for it.
                      Opacity(
                        opacity: _isLast ? 1 : 0,
                        child: IgnorePointer(
                          ignoring: !_isLast,
                          child: VoteChainTextButton(
                            label: l10n.onboardingHaveAccount,
                            expanded: true,
                            onPressed: () => _finish(AuthRoutes.login),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageData {
  const _PageData({
    required this.icon,
    required this.badge,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final IconData badge;
  final String title;
  final String body;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data, required this.active});

  final _PageData data;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final urdu = AppTypography.isUrdu(Localizations.localeOf(context));

    return LayoutBuilder(
      builder: (context, constraints) {
        // The picture shrinks on a short screen so the text always fits.
        final artSize = (constraints.maxHeight * 0.36).clamp(130.0, 200.0);

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: VoteChainFillScroll(
            child: Column(
              children: [
                const Spacer(flex: 2),
                _Illustration(
                  icon: data.icon,
                  badge: data.badge,
                  active: active,
                  size: artSize,
                ),
                const Spacer(),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge?.copyWith(
                    color: AppColors.onSurface,
                    // Nastaliq is tall: a slightly smaller size keeps a title
                    // on one or two balanced lines.
                    fontSize: urdu ? 24 : 27,
                    height: urdu ? 2.0 : 1.3,
                  ),
                ),
                SizedBox(height: urdu ? 16 : 18),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 330),
                  child: Text(
                    data.body,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: urdu ? 2.1 : 1.6,
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A glowing disc with a large icon and a smaller badge, drawn in code so the
/// onboarding needs no image files and works offline.
class _Illustration extends StatelessWidget {
  const _Illustration({
    required this.icon,
    required this.badge,
    required this.active,
    required this.size,
  });

  final IconData icon;
  final IconData badge;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = size / 200;
    final art = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryDisplay.withValues(alpha: 0.10),
                  AppColors.primaryDisplay.withValues(alpha: 0.01),
                ],
              ),
            ),
          ),
          Container(
            width: 156 * scale,
            height: 156 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainer,
              border: Border.all(
                color: AppColors.primaryDisplay.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child:
                Icon(icon, size: 66 * scale, color: AppColors.primaryDisplay),
          ),
          PositionedDirectional(
            end: 22 * scale,
            bottom: 26 * scale,
            child: Container(
              padding: EdgeInsets.all(10 * scale),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer,
                border: Border.all(color: AppColors.brandNeutral, width: 4),
              ),
              child: Icon(
                badge,
                size: 28 * scale,
                color: AppColors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );

    // Replays the entrance whenever the page becomes the visible one.
    return art.animate(key: ValueKey(active)).fadeIn(duration: 350.ms).scale(
          begin: const Offset(0.88, 0.88),
          duration: 450.ms,
          curve: Curves.easeOutBack,
        );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: i == index
                  ? AppColors.primaryDisplay
                  : AppColors.onSurfaceVariant.withValues(alpha: 0.35),
            ),
          ),
      ],
    );
  }
}
