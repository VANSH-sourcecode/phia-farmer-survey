import 'package:flutter/widgets.dart';

/// Defines the standard border radius values used throughout the app.
///
/// This ensures that corner radii are consistent across all components,
/// contributing to a polished and cohesive user interface.
class AppRadius {
  // This class is not meant to be instantiated.
  AppRadius._();

  /// Small radius: 4.0
  static const double sm = 4.0;
  static final BorderRadius smRadius = BorderRadius.circular(sm);

  /// Medium radius: 8.0
  static const double md = 8.0;
  static final BorderRadius mdRadius = BorderRadius.circular(md);

  /// Large radius: 12.0
  static const double lg = 12.0;
  static final BorderRadius lgRadius = BorderRadius.circular(lg);

  /// Extra-large radius: 16.0
  static const double xl = 16.0;
  static final BorderRadius xlRadius = BorderRadius.circular(xl);

  /// Fully rounded (for circular elements).
  static const double full = 9999.0;
  static final BorderRadius fullRadius = BorderRadius.circular(full);
}
