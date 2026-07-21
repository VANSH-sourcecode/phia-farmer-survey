import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography tokens for the Terra design language.
///
/// Uses the Inter typeface throughout.  Provides a complete
/// [TextTheme] via [GoogleFonts.interTextTheme], plus weight
/// constants and a convenience helper for the common
/// `copyWith` pattern.
class AppTypography {
  // This class is not meant to be instantiated.
  AppTypography._();

  // ── Font weight constants ─────────────────────────────────────────────
  static const FontWeight thin = FontWeight.w100;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;

  // ── Text theme ────────────────────────────────────────────────────────

  /// The full Material 3 text theme in Inter, used across light and dark.
  static final TextTheme textTheme = GoogleFonts.interTextTheme(
    const TextTheme(
      // Display
      displayLarge: TextStyle(fontWeight: FontWeight.w400),
      displayMedium: TextStyle(fontWeight: FontWeight.w400),
      displaySmall: TextStyle(fontWeight: FontWeight.w400),

      // Headline
      headlineLarge: TextStyle(fontWeight: FontWeight.w600),
      headlineMedium: TextStyle(fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(fontWeight: FontWeight.w600),

      // Title
      titleLarge: TextStyle(fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontWeight: FontWeight.w500),
      titleSmall: TextStyle(fontWeight: FontWeight.w500),

      // Body
      bodyLarge: TextStyle(fontWeight: FontWeight.w400),
      bodyMedium: TextStyle(fontWeight: FontWeight.w400),
      bodySmall: TextStyle(fontWeight: FontWeight.w400),

      // Label
      labelLarge: TextStyle(fontWeight: FontWeight.w500),
      labelMedium: TextStyle(fontWeight: FontWeight.w500),
      labelSmall: TextStyle(fontWeight: FontWeight.w500),
    ),
  );

  // ── Shorthand helper ──────────────────────────────────────────────────

  /// Build a style from a [TextTheme] text style with optional overrides.
  ///
  /// ```dart
  /// AppTypography.style(
  ///   context: context,
  ///   style: Theme.of(context).textTheme.titleMedium,
  ///   weight: AppTypography.bold,
  /// )
  /// ```
  ///
  /// This avoids the repetitive `copyWith` calls scattered through screens.
  static TextStyle style({
    TextStyle? base,
    FontWeight? weight,
    double? size,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    return (base ?? const TextStyle()).copyWith(
      fontWeight: weight,
      fontSize: size,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      decoration: decoration,
      decorationColor: decorationColor,
    );
  }
}
