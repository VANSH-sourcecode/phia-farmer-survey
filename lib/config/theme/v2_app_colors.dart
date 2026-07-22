import 'package:flutter/material.dart';

// Using a class-based approach for better organization and scalability.
class V2AppColors {
  // Prevent instantiation
  V2AppColors._();

  // Light Theme Colors
  static const Color lightPrimary = Color(0xFF005B41);
  static const Color onLightPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF76F8BD);
  static const Color onLightPrimaryContainer = Color(0xFF002115);

  static const Color lightSecondary = Color(0xFF4C6358);
  static const Color onLightSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFCFE9DA);
  static const Color onLightSecondaryContainer = Color(0xFF092017);

  static const Color lightTertiary = Color(0xFF3E6389);
  static const Color onLightTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFFD4E4FF);
  static const Color onLightTertiaryContainer = Color(0xFF001E35);

  static const Color lightError = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color onLightErrorContainer = Color(0xFF410002);

  static const Color lightBackground = Color(0xFFF7FBF6); // Soft, off-white
  static const Color onLightBackground = Color(0xFF191C1A);

  static const Color lightSurface = Color(0xFFF7FBF6);
  static const Color onLightSurface = Color(0xFF191C1A);

  // Surface variants for layered UI
  static const Color lightSurfaceVariant = Color(0xFFDBE5DE);
  static const Color onLightSurfaceVariant = Color(0xFF404944);
  static const Color lightSurfaceTint = Color(0xFFE0E0E0); // For a subtle tint on cards

  static const Color lightOutline = Color(0xFF707973);
  static const Color lightOutlineVariant = Color(0xFFBFC9C2);

  static const Color lightScrim = Color(0xFF000000);
  static const Color lightShadow = Color(0xFF000000);

  // Specific UI element colors
  static const Color lightSuccess = Color(0xFF28A745);
  static const Color lightWarning = Color(0xFFFFC107);
  static const Color lightInfo = Color(0xFF17A2B8);

  // Dark Theme Colors
  static const Color darkPrimary = Color(0xFF57DBA2);
  static const Color onDarkPrimary = Color(0xFF003827);
  static const Color darkPrimaryContainer = Color(0xFF005139);
  static const Color onDarkPrimaryContainer = Color(0xFF76F8BD);

  static const Color darkSecondary = Color(0xFFB3CCBF);
  static const Color onDarkSecondary = Color(0xFF1F352B);
  static const Color darkSecondaryContainer = Color(0xFF354B41);
  static const Color onDarkSecondaryContainer = Color(0xFFCFE9DA);

  static const Color darkTertiary = Color(0xFFA4C9E6);
  static const Color onDarkTertiary = Color(0xFF0A3458);
  static const Color darkTertiaryContainer = Color(0xFF264B70);
  static const Color onDarkTertiaryContainer = Color(0xFFD4E4FF);

  static const Color darkError = Color(0xFFFFB4AB);
  static const Color onDarkError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color onDarkErrorContainer = Color(0xFFFFB4AB);

  static const Color darkBackground = Color(0xFF121413); // Rich, near-black
  static const Color onDarkBackground = Color(0xFFE1E3E1);

  static const Color darkSurface = Color(0xFF1A1C1A); // Layered surface
  static const Color onDarkSurface = Color(0xFFE1E3E1);

  // Surface variants for layered UI
  static const Color darkSurfaceVariant = Color(0xFF404944);
  static const Color onDarkSurfaceVariant = Color(0xFFBFC9C2);
  static const Color darkSurfaceTint = Color(0xFF424242);

  static const Color darkOutline = Color(0xFF8A938D);
  static const Color darkOutlineVariant = Color(0xFF404944);

  static const Color darkScrim = Color(0xFF000000);
  static const Color darkShadow = Color(0xFF000000);

  // Specific UI element colors
  static const Color darkSuccess = Color(0xFF28A745);
  static const Color darkWarning = Color(0xFFFFC107);
  static const Color darkInfo = Color(0xFF17A2B8);

  // Gradients
  static const Gradient lightBackgroundGradient = LinearGradient(
    colors: [Color(0xFFF7FBF6), Color(0xFFF0F5F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient darkBackgroundGradient = LinearGradient(
    colors: [Color(0xFF121413), Color(0xFF1A1C1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
