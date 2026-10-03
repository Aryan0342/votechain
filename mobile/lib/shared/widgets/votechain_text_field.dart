import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

/// Stitch-matched text field with leading icon and focus glow.
class VoteChainTextField extends StatelessWidget {
  const VoteChainTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
    this.inputFormatters,
    this.autofillHints,
    this.latinInput = false,
    this.prefix,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  /// For phone numbers and similar Latin-only input: keeps the text running
  /// left-to-right (so "+92 300 1234567" is not scrambled inside a right-to-left
  /// screen) while still aligning it to the screen's reading side.
  final bool latinInput;

  /// Shown at the start of the field instead of [icon] (e.g. a country picker).
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Focus(
          child: Builder(
            builder: (context) {
              final focused = Focus.of(context).hasFocus;
              final hasError = errorText != null && errorText!.isNotEmpty;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                // Clip to the rounded border so nothing inside pokes past
                // the corners.
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  // The fill lives here (not in the InputDecoration) so it
                  // follows the rounded corners instead of being a square.
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppRadius.inputBorder,
                  border: Border.all(
                    color: hasError
                        ? AppColors.error
                        : focused
                            ? AppColors.brandSecondary
                            : AppColors.outlineVariant,
                    width: 1,
                  ),
                  boxShadow: focused && !hasError
                      ? [
                          BoxShadow(
                            color: AppColors.primaryDisplay.withValues(
                              alpha: 0.2,
                            ),
                            blurRadius: 15,
                          ),
                        ]
                      : null,
                ),
                child: Directionality(
                  textDirection: latinInput
                      ? TextDirection.ltr
                      : Directionality.of(context),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    keyboardType: keyboardType,
                    textInputAction: textInputAction,
                    obscureText: obscureText,
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                    inputFormatters: inputFormatters,
                    autofillHints: autofillHints,
                    textDirection: latinInput ? TextDirection.ltr : null,
                    style: latinInput
                        ? GoogleFonts.inter(textStyle: textTheme.bodyMedium)
                        : textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: latinInput
                          ? GoogleFonts.inter(
                              textStyle: textTheme.bodyMedium,
                              color: AppColors.onSurfaceVariant
                                  .withValues(alpha: 0.6),
                            )
                          : null,
                      hintTextDirection: latinInput ? TextDirection.ltr : null,
                      filled: false,
                      isDense: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      prefixIcon: prefix ??
                          Icon(
                            icon,
                            color: focused
                                ? AppColors.primaryDisplay
                                : AppColors.onSurfaceVariant,
                          ),
                      suffixIcon: suffix,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
            child: Text(
              errorText!,
              style: textTheme.labelMedium?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }

  bool get hasError => errorText != null && errorText!.isNotEmpty;
}
