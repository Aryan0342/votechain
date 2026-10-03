import 'package:flutter/material.dart';

/// VoteChain color tokens sourced from Google Stitch / [docs/STITCH_ANALYSIS.md].
///
/// All colors are defined here — widgets must never hardcode hex values.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────
  static const Color brandPrimary = Color(0xFF22C55E);
  static const Color brandSecondary = Color(0xFF3B82F6);
  static const Color brandTertiary = Color(0xFF8B5CF6);
  static const Color brandNeutral = Color(0xFF0B1020);

  // ── Surfaces (Material 3 tonal scale) ───────────────────────────────────
  static const Color surfaceContainerLowest = Color(0xFF0B1020);
  static const Color surface = Color(0xFF0B1020);
  static const Color surfaceDim = Color(0xFF0B1020);
  static const Color surfaceContainerLow = Color(0xFF101729);
  static const Color surfaceContainer = Color(0xFF141B2D);
  static const Color surfaceContainerHigh = Color(0xFF1B2336);
  static const Color surfaceContainerHighest = Color(0xFF283247);
  static const Color surfaceBright = Color(0xFF3A465E);
  static const Color surfaceVariant = Color(0xFF283247);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color onSurface = Color(0xFFF3F6FC);
  static const Color onSurfaceVariant = Color(0xFFB3BED1);
  static const Color textSecondary = Color(0xFF8390A6);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ── Primary / Secondary / Tertiary (M3 mapped) ───────────────────────────
  static const Color primaryDisplay = Color(0xFF4ADE80);
  static const Color primaryContainer = Color(0xFF22C55E);
  static const Color onPrimaryContainer = Color(0xFF07140B);
  static const Color secondaryContainer = Color(0xFF172D50);
  static const Color onSecondaryContainer = Color(0xFFBFD6FF);
  static const Color tertiaryContainer = Color(0xFFA476FF);
  static const Color onTertiaryContainer = Color(0xFF36007D);

  // ── Outline & borders ────────────────────────────────────────────────────
  static const Color outline = Color(0xFF3A465E);
  static const Color outlineVariant = Color(0xFF303B51);
  static const Color borderSubtle = Color(0x1AFFFFFF);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFF87171);
  static const Color errorText = Color(0xFFFCA5A5);
  static const Color errorContainer = Color(0xFF421D25);
  static const Color onError = Color(0xFF2B0B0F);
  static const Color warning = Color(0xFFFBBF24);
  static const Color success = primaryDisplay;
  static const Color disabled = Color(0xFF475569);

  // ── Skeleton / shimmer ───────────────────────────────────────────────────
  static const Color skeletonBase = surfaceContainer;
  static const Color skeletonHighlight = surface;

  /// Material 3 [ColorScheme] for VoteChain dark theme (primary mode).
  static ColorScheme get darkColorScheme => const ColorScheme(
        brightness: Brightness.dark,
        primary: brandPrimary,
        onPrimary: onPrimaryContainer,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: brandSecondary,
        onSecondary: onPrimary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: brandTertiary,
        onTertiary: onPrimary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: errorText,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        shadow: Colors.black,
        scrim: Colors.black54,
        inverseSurface: onSurface,
        onInverseSurface: surfaceContainerHighest,
        inversePrimary: primaryDisplay,
        surfaceTint: primaryDisplay,
        surfaceContainerHighest: surfaceContainerHighest,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainer: surfaceContainer,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceBright: surfaceBright,
        surfaceDim: surfaceDim,
      );
}
