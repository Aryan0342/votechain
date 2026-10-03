import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// VoteChain typography tokens — Poppins headings, Inter body.
///
/// Stitch scale from [docs/STITCH_ANALYSIS.md]; maps to M3 [TextTheme] roles.
/// `context.tracking(1.2)`: letter spacing that is dropped for Urdu, whose
/// letters join into each other and break apart when spaced.
extension AppTypographyContext on BuildContext {
  double tracking(double value) =>
      AppTypography.isUrdu(Localizations.localeOf(this)) ? 0 : value;
}

abstract final class AppTypography {
  /// Urdu is set in Noto Nastaliq Urdu. Nastaliq has tall, stacked glyphs, so
  /// it needs a larger size and generous line height, and letter spacing must
  /// be zero because Urdu letters join into one another.
  static bool isUrdu(Locale locale) => locale.languageCode == 'ur';

  static TextStyle _urdu(
    TextStyle style, {
    double scale = 1.1,
    double height = 1.9,
  }) {
    return GoogleFonts.notoNastaliqUrdu(
      textStyle: style.copyWith(
        fontSize: (style.fontSize ?? 14) * scale,
        height: height,
        letterSpacing: 0,
      ),
    );
  }

  /// The text theme for [locale]: Poppins/Inter for English, Nastaliq for Urdu.
  static TextTheme textThemeFor(Locale locale) {
    final english = textTheme;
    if (!isUrdu(locale)) return english;

    TextStyle? urdu(TextStyle? style, {double height = 1.9}) =>
        style == null ? null : _urdu(style, height: height);

    return TextTheme(
      displayLarge: urdu(english.displayLarge, height: 2.0),
      displayMedium: urdu(english.displayMedium, height: 2.0),
      displaySmall: urdu(english.displaySmall, height: 2.0),
      headlineLarge: urdu(english.headlineLarge, height: 2.0),
      headlineMedium: urdu(english.headlineMedium, height: 2.05),
      headlineSmall: urdu(english.headlineSmall, height: 2.1),
      titleLarge: urdu(english.titleLarge, height: 2.1),
      titleMedium: urdu(english.titleMedium, height: 2.15),
      titleSmall: urdu(english.titleSmall, height: 2.15),
      bodyLarge: urdu(english.bodyLarge, height: 2.4),
      bodyMedium: urdu(english.bodyMedium, height: 2.4),
      bodySmall: urdu(english.bodySmall, height: 2.4),
      labelLarge: urdu(english.labelLarge, height: 2.1),
      labelMedium: urdu(english.labelMedium, height: 2.1),
      labelSmall: urdu(english.labelSmall, height: 2.1),
    );
  }

  static TextStyle statusBadgeFor(Locale locale) =>
      isUrdu(locale) ? _urdu(statusBadge, height: 1.6) : statusBadge;

  static TextStyle buttonLabelFor(Locale locale) =>
      isUrdu(locale) ? _urdu(buttonLabel, height: 1.5) : buttonLabel;

  static TextTheme get textTheme {
    final poppins = GoogleFonts.poppinsTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    );
    final inter = GoogleFonts.interTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    );

    return TextTheme(
      // Poppins — headlines
      displayLarge: poppins.displayLarge?.copyWith(
        fontSize: 40,
        height: 48 / 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppColors.onSurface,
      ),
      displayMedium: poppins.displayMedium?.copyWith(
        fontSize: 30,
        height: 36 / 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppColors.onSurface,
      ),
      displaySmall: poppins.displaySmall?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
      headlineLarge: poppins.headlineLarge?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
      headlineMedium: poppins.headlineMedium?.copyWith(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
      headlineSmall: poppins.headlineSmall?.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),
      titleLarge: poppins.titleLarge?.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),
      titleMedium: poppins.titleMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),
      titleSmall: poppins.titleSmall?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),

      // Inter — body
      bodyLarge: inter.bodyLarge?.copyWith(
        fontSize: 18,
        height: 28 / 18,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      ),
      bodyMedium: inter.bodyMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      ),
      bodySmall: inter.bodySmall?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      ),

      // Inter — labels
      labelLarge: inter.labelLarge?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.onSurface,
      ),
      labelMedium: inter.labelMedium?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: AppColors.onSurfaceVariant,
      ),
      labelSmall: inter.labelSmall?.copyWith(
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: AppColors.textSecondary,
      ),
    );
  }

  /// Status badges — label-md, all-caps (apply `.toUpperCase()` at call site).
  static TextStyle get statusBadge => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      );

  /// Transaction hashes and receipt IDs — monospace Inter.
  static TextStyle get transactionHash => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.25,
        fontFeatures: const [
          FontFeature.tabularFigures(),
          // Inter would otherwise draw the x in "0x…" as a multiplication sign.
          FontFeature.disable('calt'),
        ],
      ).copyWith(
        fontFamilyFallback: const ['monospace'],
      );

  /// Button label — label-lg on primary buttons.
  static TextStyle get buttonLabel => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.onPrimary,
      );
}
