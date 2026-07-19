import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Defines the application's main theme.
///
/// This class configures the visual appearance of the entire app, bringing
/// together the color scheme, typography, spacing, and component styles
/// into a cohesive Material 3 design system.
class AppTheme {
  // This class is not meant to be instantiated.
  AppTheme._();

  /// The light theme configuration for the application.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: AppColors.lightColorScheme,
    textTheme: AppTypography.textTheme,
    scaffoldBackgroundColor: AppColors.lightColorScheme.background,

    // --- Component Themes ---

    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 2.0,
      shadowColor: AppColors.lightColorScheme.shadow.withOpacity(0.1),
      backgroundColor: AppColors.lightColorScheme.background,
      foregroundColor: AppColors.lightColorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgRadius,
        side: BorderSide(
          color: AppColors.lightColorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      color: AppColors.lightColorScheme.surface,
      clipBehavior: Clip.antiAlias,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightColorScheme.surfaceVariant.withOpacity(0.5),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide(
          color: AppColors.lightColorScheme.primary,
          width: 2.0,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide(
          color: AppColors.lightColorScheme.error,
          width: 1.0,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide(
          color: AppColors.lightColorScheme.error,
          width: 2.0,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        textStyle: AppTypography.textTheme.labelLarge,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        side: BorderSide(
          color: AppColors.lightColorScheme.outline,
          width: 1.5,
        ),
        textStyle: AppTypography.textTheme.labelLarge,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        textStyle: AppTypography.textTheme.labelLarge,
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
      backgroundColor: AppColors.lightColorScheme.inverseSurface,
      contentTextStyle: TextStyle(
        color: AppColors.lightColorScheme.onInverseSurface,
      ),
      elevation: 4.0,
    ),

    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgRadius),
      backgroundColor: AppColors.lightColorScheme.surface,
      elevation: 8.0,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      backgroundColor: AppColors.lightColorScheme.surface,
      modalBackgroundColor: AppColors.lightColorScheme.surface,
      clipBehavior: Clip.antiAlias,
      elevation: 4.0,
      modalElevation: 4.0,
    ),
  );

  /// The dark theme configuration for the application.
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: AppColors.darkColorScheme,
    textTheme: AppTypography.textTheme,
    scaffoldBackgroundColor: AppColors.darkColorScheme.background,

    // --- Component Themes ---

    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 2.0,
      shadowColor: AppColors.darkColorScheme.shadow.withOpacity(0.1),
      backgroundColor: AppColors.darkColorScheme.background,
      foregroundColor: AppColors.darkColorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgRadius,
        side: BorderSide(
          color: AppColors.darkColorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      color: AppColors.darkColorScheme.surface,
      clipBehavior: Clip.antiAlias,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkColorScheme.surfaceVariant.withOpacity(0.5),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide(
          color: AppColors.darkColorScheme.primary,
          width: 2.0,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide(
          color: AppColors.darkColorScheme.error,
          width: 1.0,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdRadius,
        borderSide: BorderSide(
          color: AppColors.darkColorScheme.error,
          width: 2.0,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        textStyle: AppTypography.textTheme.labelLarge,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        side: BorderSide(
          color: AppColors.darkColorScheme.outline,
          width: 1.5,
        ),
        textStyle: AppTypography.textTheme.labelLarge,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        textStyle: AppTypography.textTheme.labelLarge,
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
      backgroundColor: AppColors.darkColorScheme.inverseSurface,
      contentTextStyle: TextStyle(
        color: AppColors.darkColorScheme.onInverseSurface,
      ),
      elevation: 4.0,
    ),

    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgRadius),
      backgroundColor: AppColors.darkColorScheme.surface,
      elevation: 8.0,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      backgroundColor: AppColors.darkColorScheme.surface,
      modalBackgroundColor: AppColors.darkColorScheme.surface,
      clipBehavior: Clip.antiAlias,
      elevation: 4.0,
      modalElevation: 4.0,
    ),
  );
}
