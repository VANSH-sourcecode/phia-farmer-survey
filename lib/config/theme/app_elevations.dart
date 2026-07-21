import 'package:flutter/material.dart';

/// Central elevation and shadow tokens for the Terra design language.
///
/// Raw elevation values map to Material 3 elevation levels.  Each level has
/// a corresponding light and dark [BoxShadow] preset computed from the
/// elevation's ambient/directional opacity formula.
class AppElevations {
  AppElevations._();

  // ── Raw elevation values ──────────────────────────────────────────────
  static const double none = 0;
  static const double xs = 1;
  static const double sm = 2;
  static const double md = 4;
  static const double lg = 8;
  static const double xl = 12;
  static const double xxl = 16;
  static const double xxxl = 24;

  // ── Shadow presets — light ────────────────────────────────────────────
  static List<BoxShadow> get lightShadowXs =>
      _buildShadows(1, 0.04, 0.02, offset: 0.5);
  static List<BoxShadow> get lightShadowSm =>
      _buildShadows(2, 0.06, 0.03, offset: 1);
  static List<BoxShadow> get lightShadowMd =>
      _buildShadows(4, 0.08, 0.04, offset: 2);
  static List<BoxShadow> get lightShadowLg =>
      _buildShadows(8, 0.10, 0.05, offset: 4);
  static List<BoxShadow> get lightShadowXl =>
      _buildShadows(12, 0.12, 0.06, offset: 6);
  static List<BoxShadow> get lightShadowXxl =>
      _buildShadows(16, 0.14, 0.07, offset: 8);
  static List<BoxShadow> get lightShadowXxxl =>
      _buildShadows(24, 0.16, 0.08, offset: 12);

  // ── Shadow presets — dark ─────────────────────────────────────────────
  static List<BoxShadow> get darkShadowXs =>
      _buildShadows(1, 0.08, 0.04, offset: 0.5);
  static List<BoxShadow> get darkShadowSm =>
      _buildShadows(2, 0.10, 0.05, offset: 1);
  static List<BoxShadow> get darkShadowMd =>
      _buildShadows(4, 0.12, 0.06, offset: 2);
  static List<BoxShadow> get darkShadowLg =>
      _buildShadows(8, 0.14, 0.07, offset: 4);
  static List<BoxShadow> get darkShadowXl =>
      _buildShadows(12, 0.16, 0.08, offset: 6);
  static List<BoxShadow> get darkShadowXxl =>
      _buildShadows(16, 0.18, 0.09, offset: 8);
  static List<BoxShadow> get darkShadowXxxl =>
      _buildShadows(24, 0.20, 0.10, offset: 12);

  // ── Public helpers ────────────────────────────────────────────────────

  /// Returns the light shadow preset for a given elevation level.
  static List<BoxShadow> lightShadow(double elevation) {
    return _buildShadows(elevation, _ambientAlpha(elevation, light: true),
        _directionalAlpha(elevation, light: true),
        offset: elevation.clamp(0, 24) / 2);
  }

  /// Returns the dark shadow preset for a given elevation level.
  static List<BoxShadow> darkShadow(double elevation) {
    return _buildShadows(elevation, _ambientAlpha(elevation, light: false),
        _directionalAlpha(elevation, light: false),
        offset: elevation.clamp(0, 24) / 2);
  }

  // ── Internal helpers ──────────────────────────────────────────────────

  static List<BoxShadow> _buildShadows(
    double elevation,
    double ambientAlpha,
    double directionalAlpha, {
    double offset = 0,
  }) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: ambientAlpha),
        blurRadius: elevation,
        offset: Offset.zero,
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: directionalAlpha),
        blurRadius: elevation,
        offset: Offset(0, offset),
      ),
    ];
  }

  /// Approximates Material 3 ambient shadow alpha from elevation.
  static double _ambientAlpha(double elevation, {required bool light}) {
    // Light: 0.02 → 0.16 as elevation climbs to 24.
    // Dark:  0.04 → 0.20 (darker ambient for dark mode visibility).
    final base = light ? 0.02 : 0.04;
    final slope = light ? 0.0058 : 0.0067;
    return (base + slope * elevation.clamp(0, 24)).clamp(0, 0.25);
  }

  /// Approximates Material 3 directional shadow alpha from elevation.
  static double _directionalAlpha(double elevation, {required bool light}) {
    final base = light ? 0.01 : 0.02;
    final slope = light ? 0.0029 : 0.0033;
    return (base + slope * elevation.clamp(0, 24)).clamp(0, 0.15);
  }
}
