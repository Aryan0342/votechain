import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/locale_controller.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_background.dart';
import '../../../../shared/widgets/votechain_fill_scroll.dart';
import '../../../../shared/widgets/votechain_language_sheet.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../authentication/presentation/auth_routes.dart';

/// First screen a new voter sees after the splash: pick English or Urdu.
///
/// Tapping a language switches the whole screen at once, so the voter sees
/// straight away what they are choosing. It is saved when they continue.
class LanguageSelectionPage extends ConsumerStatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  ConsumerState<LanguageSelectionPage> createState() =>
      _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends ConsumerState<LanguageSelectionPage> {
  @override
  void initState() {
    super.initState();
    // Start on the phone's own language (Urdu phones start on Urdu).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = ref.read(localeControllerProvider.notifier);
      if (!ref.read(localeControllerProvider).chosen) {
        controller.preview(AppLanguages.fromDevice());
      }
    });
  }

  Future<void> _continue() async {
    final locale = ref.read(localeControllerProvider).locale;
    await ref.read(localeControllerProvider.notifier).confirm(locale);
    if (!mounted) return;

    final seen = await ref.read(appPreferencesProvider).readOnboardingSeen();
    if (!mounted) return;
    context.go(seen ? AuthRoutes.login : AuthRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(localeControllerProvider).locale;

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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(flex: 2),
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceContainer,
                          border: Border.all(
                            color:
                                AppColors.primaryDisplay.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Icon(
                          Icons.translate_rounded,
                          size: 36,
                          color: AppColors.primaryDisplay,
                        ),
                      ).animate().fadeIn(duration: 400.ms).scale(
                            begin: const Offset(0.8, 0.8),
                            curve: Curves.easeOutBack,
                          ),
                    ),
                    const SizedBox(height: 32),
                    // Both languages are always shown here, so a voter who
                    // cannot read one can still read the other.
                    Text(
                      'Choose your language',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'اپنی زبان منتخب کریں',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoNastaliqUrdu(
                        fontSize: 23,
                        height: 2.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDisplay,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    for (final option in languageOptions()) ...[
                      LanguageCard(
                        option: option,
                        selected:
                            option.locale.languageCode == current.languageCode,
                        onTap: () => ref
                            .read(localeControllerProvider.notifier)
                            .preview(option.locale),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    const Spacer(flex: 2),
                    VoteChainPrimaryButton(
                      label: context.l10n.commonContinue,
                      icon: AppIcons.arrowForward,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: AppSpacing.xl),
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
