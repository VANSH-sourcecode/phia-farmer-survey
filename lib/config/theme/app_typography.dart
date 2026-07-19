import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Defines the typographic styles for the application.
///
/// It uses the 'Inter' font from the `google_fonts` package and applies it
/// to the Material 3 type scale, creating a clean and readable text hierarchy.
class AppTypography {
  // This class is not meant to be instantiated.
  AppTypography._();

  /// The complete text theme for the application, using the 'Inter' font.
  /// This should be applied to `ThemeData.textTheme`.
  static final TextTheme textTheme = GoogleFonts.interTextTheme();
}
