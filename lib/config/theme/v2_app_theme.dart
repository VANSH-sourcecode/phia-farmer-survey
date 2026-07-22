import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_colors.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_typography.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';

class V2AppTheme {
  V2AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: V2AppColors.lightPrimary,
        onPrimary: V2AppColors.onLightPrimary,
        primaryContainer: V2AppColors.lightPrimaryContainer,
        onPrimaryContainer: V2AppColors.onLightPrimaryContainer,
        secondary: V2AppColors.lightSecondary,
        onSecondary: V2AppColors.onLightSecondary,
        secondaryContainer: V2AppColors.lightSecondaryContainer,
        onSecondaryContainer: V2AppColors.onLightSecondaryContainer,
        tertiary: V2AppColors.lightTertiary,
        onTertiary: V2AppColors.onLightTertiary,
        tertiaryContainer: V2AppColors.lightTertiaryContainer,
        onTertiaryContainer: V2AppColors.onLightTertiaryContainer,
        error: V2AppColors.lightError,
        onError: V2AppColors.onError,
        errorContainer: V2AppColors.lightErrorContainer,
        onErrorContainer: V2AppColors.onLightErrorContainer,
        background: V2AppColors.lightBackground,
        onBackground: V2AppColors.onLightBackground,
        surface: V2AppColors.lightSurface,
        onSurface: V2AppColors.onLightSurface,
        surfaceVariant: V2AppColors.lightSurfaceVariant,
        onSurfaceVariant: V2AppColors.onLightSurfaceVariant,
        outline: V2AppColors.lightOutline,
        outlineVariant: V2AppColors.lightOutlineVariant,
        scrim: V2AppColors.lightScrim,
        shadow: V2AppColors.lightShadow,
        inversePrimary: V2AppColors.darkPrimary,
        inverseSurface: V2AppColors.darkSurface,
        onInverseSurface: V2AppColors.onDarkSurface,
        surfaceTint: V2AppColors.lightPrimary,
      ),
      scaffoldBackgroundColor: V2AppColors.lightBackground,
      textTheme: V2AppTypography.textTheme,
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: V2AppRadius.allLg),
        color: V2AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: V2AppRadius.allMd,
          borderSide: BorderSide(color: V2AppColors.lightOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: V2AppRadius.allMd,
          borderSide: BorderSide(color: V2AppColors.lightOutlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: V2AppRadius.allMd,
          borderSide: BorderSide(color: V2AppColors.lightPrimary, width: 2.0),
        ),
        filled: true,
        fillColor: V2AppColors.lightSurfaceVariant.withOpacity(0.4),
      ),
      buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: V2AppRadius.allXl),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: V2AppColors.lightPrimary,
        foregroundColor: V2AppColors.onLightPrimary,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: V2AppColors.darkPrimary,
        onPrimary: V2AppColors.onDarkPrimary,
        primaryContainer: V2AppColors.darkPrimaryContainer,
        onPrimaryContainer: V2AppColors.onDarkPrimaryContainer,
        secondary: V2AppColors.darkSecondary,
        onSecondary: V2AppColors.onDarkSecondary,
        secondaryContainer: V2AppColors.darkSecondaryContainer,
        onSecondaryContainer: V2AppColors.onDarkSecondaryContainer,
        tertiary: V2AppColors.darkTertiary,
        onTertiary: V2AppColors.onDarkTertiary,
        tertiaryContainer: V2AppColors.darkTertiaryContainer,
        onTertiaryContainer: V2AppColors.onDarkTertiaryContainer,
        error: V2AppColors.darkError,
        onError: V2AppColors.onDarkError,
        errorContainer: V2AppColors.darkErrorContainer,
        onErrorContainer: V2AppColors.onDarkErrorContainer,
        background: V2AppColors.darkBackground,
        onBackground: V2AppColors.onDarkBackground,
        surface: V2AppColors.darkSurface,
        onSurface: V2AppColors.onDarkSurface,
        surfaceVariant: V2AppColors.darkSurfaceVariant,
        onSurfaceVariant: V2AppColors.onDarkSurfaceVariant,
        outline: V2AppColors.darkOutline,
        outlineVariant: V2AppColors.darkOutlineVariant,
        scrim: V2AppColors.darkScrim,
        shadow: V2AppColors.darkShadow,
        inversePrimary: V2AppColors.lightPrimary,
        inverseSurface: V2AppColors.lightSurface,
        onInverseSurface: V2AppColors.onLightSurface,
        surfaceTint: V2AppColors.darkPrimary,
      ),
      scaffoldBackgroundColor: V2AppColors.darkBackground,
      textTheme: V2AppTypography.textTheme,
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: V2AppRadius.allLg),
        color: V2AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
      ),
       inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: V2AppRadius.allMd,
          borderSide: BorderSide(color: V2AppColors.darkOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: V2AppRadius.allMd,
          borderSide: BorderSide(color: V2AppColors.darkOutlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: V2AppRadius.allMd,
          borderSide: BorderSide(color: V2AppColors.darkPrimary, width: 2.0),
        ),
        filled: true,
        fillColor: V2AppColors.darkSurfaceVariant.withOpacity(0.4),
      ),
      buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: V2AppRadius.allXl),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: V2AppColors.darkPrimary,
        foregroundColor: V2AppColors.onDarkPrimary,
      ),
    );
  }
}

extension ColorSchemeError on ColorScheme {
  Color get onErrorContainer => onLightErrorContainer;
}
