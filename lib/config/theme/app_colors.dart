import 'package:flutter/material.dart';

/// A class that holds all the color definitions for the PHIA Farmer Survey app.
///
/// This class uses a seed color to generate a Material 3 ColorScheme, ensuring
/// a cohesive and modern color palette throughout the application. It also
/// defines specific semantic colors for states like success, warning, error, and info.
class AppColors {
  // This class is not meant to be instantiated.
  AppColors._();

  /// The seed color used to generate the Material 3 ColorScheme.
  /// A deep forest green was chosen to reflect the agricultural theme.
  static const Color seedColor = Color(0xFF1B5E20);

  /// The complete Material 3 light color scheme generated from the [seedColor].
  static final ColorScheme lightColorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.light,
  );

  /// The complete Material 3 dark color scheme generated from the [seedColor].
  static final ColorScheme darkColorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.dark,
  );

  /// Core green brand colour, equivalent to [seedColor].
  static const Color primaryGreen = Color(0xFF1B5E20);

  /// Light variant of the brand green.
  static const Color primaryGreenLight = Color(0xFF4CAF50);

  /// Dark variant of the brand green (same as [seedColor]).
  static const Color primaryGreenDark = Color(0xFF1B5E20);

  // ── Sync-status indicator colours ─────────────────────────────────────
  /// Colour for draft-state indicators.
  static const Color draftColor = Color(0xFF757575); // Grey 600

  /// Colour for pending-sync indicators.
  static const Color pendingColor = Color(0xFFF57F17); // Amber 700-ish

  /// Colour for synced-state indicators.
  static const Color syncedColor = Color(0xFF2E7D32); // Green 700

  /// A semantic color to indicate a successful operation or state.
  static const Color success = Color(0xFF2E7D32);

  /// A semantic color to indicate a warning or potential issue.
  static const Color warning = Color(0xFFFFA000);

  /// A semantic color to indicate an error or failure.
  static const Color error = Color(0xFFD32F2F);

  /// A semantic color for informational messages or highlights.
  static const Color info = Color(0xFF1976D2);
}
