import 'package:flutter/material.dart';

/// Complete color tokens for the Terra design language.
///
/// Organised into:
/// 1. Brand palette (extended green family)
/// 2. Semantic colours (success, warning, error, info)
/// 3. Status indicator colours (sync states, etc.)
/// 4. Neutral palette
/// 5. Gradient endpoints
/// 6. Material 3 ColorScheme generators
/// 7. Surface container helpers
class AppColors {
  // This class is not meant to be instantiated.
  AppColors._();

  // ── Seed ──────────────────────────────────────────────────────────────

  /// Deep forest green — the PHIA brand anchor.
  static const Color seedColor = Color(0xFF1B5E20);

  // ── Extended green palette (Terra brand family) ───────────────────────
  static const Color green50 = Color(0xFFE8F5E9);
  static const Color green100 = Color(0xFFC8E6C9);
  static const Color green200 = Color(0xFFA5D6A7);
  static const Color green300 = Color(0xFF81C784);
  static const Color green400 = Color(0xFF66BB6A);
  static const Color green500 = Color(0xFF4CAF50);
  static const Color green600 = Color(0xFF43A047);
  static const Color green700 = Color(0xFF388E3C);
  static const Color green800 = Color(0xFF2E7D32);
  static const Color green900 = Color(0xFF1B5E20);

  // ── Brand aliases ─────────────────────────────────────────────────────
  static const Color primaryGreen = green900;
  static const Color primaryGreenLight = green500;
  static const Color primaryGreenDark = green900;

  // ── Neutral palette ───────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // Dark-mode surface tones (warm graphites — never pitch black)
  static const Color darkSurface = Color(0xFF1C1B1F);
  static const Color darkSurfaceContainer = Color(0xFF2B2930);
  static const Color darkSurfaceContainerHigh = Color(0xFF36343B);

  // ── Semantic colours ──────────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFFFA000);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1976D2);

  // ── Status indicator colours (sync states) ────────────────────────────
  static const Color draftColor = Color(0xFF757575); // Grey 600
  static const Color pendingColor = Color(0xFFF57F17); // Amber 700-ish
  static const Color syncedColor = Color(0xFF2E7D32); // Green 700

  // ── Gradient endpoints ────────────────────────────────────────────────
  static const Color gradientStart = Color(0xFF1B5E20);
  static const Color gradientEnd = Color(0xFF2E7D32);
  static const Color gradientSurfaceStart = Color(0xFFF1F8E9);
  static const Color gradientSurfaceEnd = Color(0xFFE8F5E9);

  // ── Material 3 ColorSchemes ───────────────────────────────────────────

  /// Light ColorScheme seeded from the PHIA brand green.
  static final ColorScheme lightColorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.light,
  );

  /// Dark ColorScheme seeded from the PHIA brand green.
  static final ColorScheme darkColorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.dark,
  );

  // ── Surface container helpers ─────────────────────────────────────────

  /// Resolve the lowest surface container from a [ColorScheme].
  static Color surfaceContainerLowest(ColorScheme cs) => cs.surface;

  /// Resolve the low surface container.
  static Color surfaceContainerLow(ColorScheme cs) => cs.surfaceContainerLow;

  /// Resolve the default surface container.
  static Color surfaceContainer(ColorScheme cs) => cs.surfaceContainer;

  /// Resolve the high surface container.
  static Color surfaceContainerHigh(ColorScheme cs) => cs.surfaceContainerHigh;

  /// Resolve the highest surface container.
  static Color surfaceContainerHighest(ColorScheme cs) =>
      cs.surfaceContainerHighest;

  /// Surface tint colour derived from the scheme's primary.
  static Color surfaceTint(ColorScheme cs) => cs.primary;
}
