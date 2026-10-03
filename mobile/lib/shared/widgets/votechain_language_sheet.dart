import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/localization/locale_controller.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

/// A language's own name, always written in its own script.
class LanguageOption {
  const LanguageOption({
    required this.locale,
    required this.name,
    required this.hint,
    required this.style,
  });

  final Locale locale;
  final String name;
  final String hint;
  final TextStyle style;
}

/// The two languages as they appear in a picker. The names stay in their own
/// script (and font) whatever language the app is currently showing.
List<LanguageOption> languageOptions() => [
      LanguageOption(
        locale: AppLanguages.english,
        name: 'English',
        hint: 'Continue in English',
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
      ),
      LanguageOption(
        locale: AppLanguages.urdu,
        name: 'اردو',
        hint: 'اردو میں جاری رکھیں',
        style: GoogleFonts.notoNastaliqUrdu(
          fontSize: 26,
          height: 1.7,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
      ),
    ];

/// One selectable language card (shared by the picker screen and the sheet).
class LanguageCard extends StatelessWidget {
  const LanguageCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hintStyle = option.locale.languageCode == 'ur'
        ? GoogleFonts.notoNastaliqUrdu(
            fontSize: 14,
            height: 1.9,
            color: AppColors.onSurfaceVariant,
          )
        : GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant);

    return Semantics(
      button: true,
      selected: selected,
      label: option.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryDisplay.withValues(alpha: 0.06)
                : AppColors.surfaceContainer,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(
              color:
                  selected ? AppColors.primaryDisplay : AppColors.borderSubtle,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.name, style: option.style),
                    if (option.locale.languageCode == 'ur')
                      const SizedBox(height: AppSpacing.sm),
                    Text(option.hint, style: hintStyle),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? AppColors.primaryDisplay
                    : AppColors.onSurfaceVariant,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet to change the language at any time.
Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTopBorder),
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final current = ref.watch(localeControllerProvider).locale;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.languageSheetTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                for (final option in languageOptions()) ...[
                  LanguageCard(
                    option: option,
                    selected:
                        option.locale.languageCode == current.languageCode,
                    onTap: () async {
                      await ref
                          .read(localeControllerProvider.notifier)
                          .confirm(option.locale);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Compact button that opens the language sheet ("🌐 English" / "🌐 اردو").
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu =
        ref.watch(localeControllerProvider).locale.languageCode == 'ur';

    return TextButton.icon(
      onPressed: () => showLanguageSheet(context, ref),
      icon: const Icon(Icons.language, size: 20),
      label: Text(
        isUrdu ? 'اردو' : 'English',
        style: isUrdu
            ? GoogleFonts.notoNastaliqUrdu(fontSize: 15, height: 1.7)
            : GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.onSurfaceVariant,
        minimumSize: const Size(0, 40),
      ),
    );
  }
}
