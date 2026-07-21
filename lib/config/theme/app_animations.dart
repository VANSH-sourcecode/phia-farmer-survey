import 'package:flutter/widgets.dart';

/// Duration and curve constants for the Terra design language.
///
/// Use these constants instead of raw `Duration` or inline `Curves.*`
/// to ensure consistent motion across the application.
class AppAnimations {
  AppAnimations._();

  // ── Durations ─────────────────────────────────────────────────────────

  /// 100 ms — micro-interactions (button press, ripple)
  static const Duration fastest = Duration(milliseconds: 100);

  /// 200 ms — small transitions (hover, focus, tooltip show/hide)
  static const Duration fast = Duration(milliseconds: 200);

  /// 350 ms — standard transitions (page routes, dialogs, menus)
  static const Duration medium = Duration(milliseconds: 350);

  /// 600 ms — prominent transitions (shared-element, large layout shifts)
  static const Duration slow = Duration(milliseconds: 600);

  /// 900 ms — emphasis transitions (hero animations, onboarding)
  static const Duration slower = Duration(milliseconds: 900);

  // ── Curves ────────────────────────────────────────────────────────────

  /// Standard ease-in (entering).
  static const Curve easeIn = Curves.easeIn;

  /// Standard ease-out (exiting).
  static const Curve easeOut = Curves.easeOut;

  /// Standard ease-in-out (most transitions).
  static const Curve easeInOut = Curves.easeInOut;

  /// Fast-in, slow-out for Material motion (cards, lists).
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;

  /// Linear for subtle continuous motion (progress indicators).
  static const Curve linear = Curves.linear;

  /// Spring-like overshoot for emphasis (badge count, FAB reveal).
  /// ponytail: replace with a custom spring curve when Flutter exposes one.
  static const Curve spring = Curves.easeOutBack;

  /// Deceleration curve for things entering the screen.
  static const Curve decelerate = Curves.decelerate;

  // ── Page transition presets ───────────────────────────────────────────

  /// Default page route transition duration.
  static const Duration pageRouteDuration = medium;

  /// Dialog show / hide duration.
  static const Duration dialogDuration = fast;

  /// Bottom sheet show / hide duration.
  static const Duration bottomSheetDuration = medium;

  /// SnackBar show / hide duration.
  static const Duration snackbarDuration = fast;

  /// Tooltip show delay before appearing.
  static const Duration tooltipShowDelay = Duration(milliseconds: 500);
}
