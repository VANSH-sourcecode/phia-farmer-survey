import 'package:flutter/widgets.dart';

/// A class that defines a consistent spacing and layout system for the app,
/// based on an 8dp grid.
///
/// This ensures visual harmony and rhythm in the UI. It provides both raw
/// double values for direct use in `SizedBox`, `Padding`, etc., and pre-made
/// `EdgeInsets` for common use cases like page and card padding.
class AppSpacing {
  // This class is not meant to be instantiated.
  AppSpacing._();

  // --- Raw Spacing Values ---
  /// Extra-extra-small spacing value: 4.0
  static const double xxs = 4.0;

  /// Extra-small spacing value: 8.0
  static const double xs = 8.0;

  /// Small spacing value: 12.0
  static const double sm = 12.0;

  /// Medium spacing value: 16.0
  static const double md = 16.0;

  /// Large spacing value: 24.0
  static const double lg = 24.0;

  /// Extra-large spacing value: 32.0
  static const double xl = 32.0;

  /// Extra-extra-large spacing value: 40.0
  static const double xxl = 40.0;

  /// Extra-extra-extra-large spacing value: 48.0
  static const double xxxl = 48.0;

  // --- Common EdgeInsets Helpers ---
  /// Standard horizontal padding for main screen content.
  /// `EdgeInsets.symmetric(horizontal: 16.0)`
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: md);

  /// Standard padding for content inside cards.
  /// `EdgeInsets.all(16.0)`
  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  /// Standard padding for content inside dialogs.
  /// `EdgeInsets.all(24.0)`
  static const EdgeInsets dialogPadding = EdgeInsets.all(lg);

  /// Standard padding for list items.
  /// `EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0)`
  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: sm);
}
