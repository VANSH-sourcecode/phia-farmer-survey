import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_elevations.dart';
import 'app_opacity.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Complete Terra Design Language for the PHIA Farmer Survey app.
///
/// Builds light and dark [ThemeData] from shared private methods,
/// each receiving the active [ColorScheme] so every component theme
/// is configured exactly once.
class AppTheme {
  // This class is not meant to be instantiated.
  AppTheme._();

  // ── Public themes ─────────────────────────────────────────────────────

  /// Premium light theme — warm, approachable, agricultural-green anchor.
  static final ThemeData lightTheme = _buildTheme(
    brightness: Brightness.light,
    cs: AppColors.lightColorScheme,
  );

  /// Premium dark theme — dark graphite / forest tones, never pitch black.
  static final ThemeData darkTheme = _buildTheme(
    brightness: Brightness.dark,
    cs: AppColors.darkColorScheme,
  );

  // ── Private builder ───────────────────────────────────────────────────

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme cs,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF8FBF5) // off-white with light green tint
          : const Color(0xFF1A1C19), // soft charcoal with green tint

      // Icon
      iconTheme: _iconTheme(cs),

      // App bar
      appBarTheme: _appBarTheme(cs),

      // Cards
      cardTheme: _cardTheme(cs),

      // Inputs
      inputDecorationTheme: _inputDecorationTheme(cs),

      // Buttons
      filledButtonTheme: _filledButtonTheme(cs),
      outlinedButtonTheme: _outlinedButtonTheme(cs),
      textButtonTheme: _textButtonTheme(cs),
      floatingActionButtonTheme: _fabTheme(cs),

      // Navigation
      navigationBarTheme: _navigationBarTheme(cs),
      navigationRailTheme: _navigationRailTheme(cs),
      drawerTheme: _drawerTheme(cs),

      // Chips & selection
      chipTheme: _chipTheme(cs),
      switchTheme: _switchTheme(cs),
      checkboxTheme: _checkboxTheme(cs),
      radioTheme: _radioTheme(cs),

      // Lists & dividers
      listTileTheme: _listTileTheme(cs),
      dividerTheme: _dividerTheme(cs),

      // Feedback
      snackBarTheme: _snackBarTheme(cs),
      dialogTheme: _dialogTheme(cs),
      bottomSheetTheme: _bottomSheetTheme(cs),
      bannerTheme: _bannerTheme(cs),
      tooltipTheme: _tooltipTheme(cs),
      popupMenuTheme: _popupMenuTheme(cs),
      progressIndicatorTheme: _progressIndicatorTheme(cs),

      // Misc
      badgeTheme: _badgeTheme(cs),
      expansionTileTheme: _expansionTileTheme(cs),
      tabBarTheme: _tabBarTheme(cs),
      searchBarTheme: _searchBarTheme(cs),
      datePickerTheme: _datePickerTheme(cs),
      timePickerTheme: _timePickerTheme(cs),
      segmentedButtonTheme: _segmentedButtonTheme(cs),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // Private component theme factories
  // ═══════════════════════════════════════════════════════════════════════

  static IconThemeData _iconTheme(ColorScheme cs) => IconThemeData(
        color: cs.onSurface,
        size: 24,
      );

  // ── AppBar ────────────────────────────────────────────────────────────

  static AppBarTheme _appBarTheme(ColorScheme cs) => AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: AppElevations.xs,
        shadowColor: cs.shadow.withValues(alpha: AppOpacity.surfaceTint),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: AppTypography.textTheme.titleMedium?.copyWith(
          color: cs.onSurface,
          fontWeight: AppTypography.semiBold,
        ),
      );

  // ── Card ──────────────────────────────────────────────────────────────

  static CardThemeData _cardTheme(ColorScheme cs) => CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgRadius,
          side: BorderSide(
            color: cs.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        color: cs.surface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
      );

  // ── Input decoration ──────────────────────────────────────────────────

  static InputDecorationTheme _inputDecorationTheme(ColorScheme cs) =>
      InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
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
          borderSide: BorderSide(color: cs.primary, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdRadius,
          borderSide: BorderSide(color: cs.error, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdRadius,
          borderSide: BorderSide(color: cs.error, width: 2.0),
        ),
        labelStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        hintStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant.withValues(alpha: AppOpacity.hintText),
        ),
        helperStyle: AppTypography.textTheme.bodySmall?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        errorStyle: AppTypography.textTheme.bodySmall?.copyWith(
          color: cs.error,
        ),
        prefixIconColor: cs.onSurfaceVariant,
        suffixIconColor: cs.onSurfaceVariant,
      );

  // ── Filled Button ─────────────────────────────────────────────────────

  static FilledButtonThemeData _filledButtonTheme(ColorScheme cs) =>
      FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          textStyle: AppTypography.textTheme.labelLarge?.copyWith(
            fontWeight: AppTypography.semiBold,
          ),
          elevation: 0,
        ),
      );

  // ── Outlined Button ───────────────────────────────────────────────────

  static OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme cs) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: BorderSide(color: cs.outline, width: 1.5),
          textStyle: AppTypography.textTheme.labelLarge?.copyWith(
            fontWeight: AppTypography.semiBold,
          ),
        ),
      );

  // ── Text Button ───────────────────────────────────────────────────────

  static TextButtonThemeData _textButtonTheme(ColorScheme cs) =>
      TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          textStyle: AppTypography.textTheme.labelLarge?.copyWith(
            fontWeight: AppTypography.semiBold,
          ),
        ),
      );

  // ── FAB ───────────────────────────────────────────────────────────────

  static FloatingActionButtonThemeData _fabTheme(ColorScheme cs) =>
      FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
        elevation: AppElevations.lg,
        highlightElevation: AppElevations.xl,
        disabledElevation: 0,
        extendedIconLabelSpacing: AppSpacing.xs,
        extendedPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.onPrimaryContainer,
        smallSizeConstraints: const BoxConstraints.tightFor(width: 40, height: 40),
        largeSizeConstraints: const BoxConstraints.tightFor(width: 56, height: 56),
      );

  // ── Navigation Bar ────────────────────────────────────────────────────

  static NavigationBarThemeData _navigationBarTheme(ColorScheme cs) =>
      NavigationBarThemeData(
        indicatorShape: RoundedRectangleBorder(
          borderRadius: AppRadius.fullRadius,
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.textTheme.labelSmall?.copyWith(
              fontWeight: AppTypography.semiBold,
              color: cs.onSecondaryContainer,
            );
          }
          return AppTypography.textTheme.labelSmall?.copyWith(
            fontWeight: AppTypography.medium,
            color: cs.onSurfaceVariant,
          );
        }),
        elevation: 0,
        backgroundColor: Colors.transparent,
        indicatorColor: cs.secondaryContainer,
        surfaceTintColor: Colors.transparent,
      );

  // ── Navigation Rail ───────────────────────────────────────────────────

  static NavigationRailThemeData _navigationRailTheme(ColorScheme cs) =>
      NavigationRailThemeData(
        indicatorShape: RoundedRectangleBorder(
          borderRadius: AppRadius.fullRadius,
        ),
        labelType: NavigationRailLabelType.selected,
        minWidth: 72,
        elevation: 0,
        backgroundColor: Colors.transparent,
        indicatorColor: cs.secondaryContainer,
      );

  // ── Drawer ────────────────────────────────────────────────────────────

  static DrawerThemeData _drawerTheme(ColorScheme cs) => DrawerThemeData(
        backgroundColor: cs.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(AppRadius.xl),
            bottomRight: Radius.circular(AppRadius.xl),
          ),
        ),
      );

  // ── Chip ──────────────────────────────────────────────────────────────

  static ChipThemeData _chipTheme(ColorScheme cs) => ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        labelStyle: AppTypography.textTheme.labelSmall ?? const TextStyle(),
        secondaryLabelStyle: AppTypography.textTheme.labelSmall ?? const TextStyle(),
        backgroundColor: cs.surfaceContainerHighest,
        selectedColor: cs.secondaryContainer,
        disabledColor: cs.surfaceContainerHighest.withValues(alpha: AppOpacity.disabledBackground),
        deleteIconColor: cs.onSurfaceVariant,
        side: BorderSide.none,
        elevation: 0,
        pressElevation: 0,
      );

  // ── Switch ────────────────────────────────────────────────────────────

  static SwitchThemeData _switchTheme(ColorScheme cs) => SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          if (states.contains(WidgetState.selected)) return cs.primary;
          return cs.surfaceContainerHighest;
        }),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          if (states.contains(WidgetState.selected)) return cs.onPrimary;
          return cs.onSurface;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return cs.outline;
        }),
      );

  // ── Checkbox ──────────────────────────────────────────────────────────

  static CheckboxThemeData _checkboxTheme(ColorScheme cs) => CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
        side: BorderSide(color: cs.outline),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          if (states.contains(WidgetState.selected)) return cs.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cs.onPrimary;
          return null;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return cs.primary.withValues(alpha: AppOpacity.press);
          }
          if (states.contains(WidgetState.hovered)) {
            return cs.primary.withValues(alpha: AppOpacity.hover);
          }
          return null;
        }),
      );

  // ── Radio ─────────────────────────────────────────────────────────────

  static RadioThemeData _radioTheme(ColorScheme cs) => RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          if (states.contains(WidgetState.selected)) return cs.primary;
          return cs.onSurface;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return cs.primary.withValues(alpha: AppOpacity.press);
          }
          return null;
        }),
      );

  // ── List Tile ─────────────────────────────────────────────────────────

  static ListTileThemeData _listTileTheme(ColorScheme cs) => ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        minLeadingWidth: 40,
        minVerticalPadding: AppSpacing.xxs,
        titleTextStyle: AppTypography.textTheme.bodyLarge?.copyWith(
          fontWeight: AppTypography.medium,
        ),
        subtitleTextStyle: AppTypography.textTheme.bodySmall?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        leadingAndTrailingTextStyle: AppTypography.textTheme.titleSmall,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
        iconColor: cs.onSurfaceVariant,
        tileColor: Colors.transparent,
        selectedTileColor: cs.primaryContainer.withValues(alpha: 0.3),
        horizontalTitleGap: 12,
      );

  // ── Divider ───────────────────────────────────────────────────────────

  static DividerThemeData _dividerTheme(ColorScheme cs) => DividerThemeData(
        thickness: 1,
        color: cs.outlineVariant.withValues(alpha: AppOpacity.divider),
        space: AppSpacing.md,
      );

  // ── SnackBar ──────────────────────────────────────────────────────────

  static SnackBarThemeData _snackBarTheme(ColorScheme cs) => SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
        backgroundColor: cs.inverseSurface,
        contentTextStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: cs.onInverseSurface,
        ),
        actionTextColor: cs.inversePrimary,
        elevation: AppElevations.xl,
        width: 320,
      );

  // ── Dialog ────────────────────────────────────────────────────────────

  static DialogThemeData _dialogTheme(ColorScheme cs) => DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevations.xxl,
        titleTextStyle: AppTypography.textTheme.titleLarge?.copyWith(
          color: cs.onSurface,
          fontWeight: AppTypography.semiBold,
        ),
        contentTextStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
      );

  // ── Bottom Sheet ──────────────────────────────────────────────────────

  static BottomSheetThemeData _bottomSheetTheme(ColorScheme cs) =>
      BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        backgroundColor: cs.surface,
        modalBackgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        elevation: AppElevations.xl,
        modalElevation: AppElevations.xl,
        showDragHandle: false,
      );

  // ── Banner ────────────────────────────────────────────────────────────

  static MaterialBannerThemeData _bannerTheme(ColorScheme cs) =>
      MaterialBannerThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        contentTextStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: cs.onSurface,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        leadingPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      );

  // ── Tooltip ───────────────────────────────────────────────────────────

  static TooltipThemeData _tooltipTheme(ColorScheme cs) => TooltipThemeData(
        decoration: BoxDecoration(
          color: cs.inverseSurface,
          borderRadius: AppRadius.smRadius,
        ),
        textStyle: AppTypography.textTheme.bodySmall?.copyWith(
          color: cs.onInverseSurface,
        ),
        verticalOffset: 28,
        preferBelow: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
      );

  // ── Popup Menu ────────────────────────────────────────────────────────

  static PopupMenuThemeData _popupMenuTheme(ColorScheme cs) =>
      PopupMenuThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
        elevation: AppElevations.lg,
        color: cs.surface,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(
          AppTypography.textTheme.bodyLarge,
        ),
        iconColor: cs.onSurfaceVariant,
      );

  // ── Progress Indicator ────────────────────────────────────────────────

  static ProgressIndicatorThemeData _progressIndicatorTheme(ColorScheme cs) =>
      ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: cs.surfaceContainerHighest,
        circularTrackColor: cs.surfaceContainerHighest,
        linearMinHeight: 4,
      );

  // ── Badge ─────────────────────────────────────────────────────────────

  static BadgeThemeData _badgeTheme(ColorScheme cs) => BadgeThemeData(
        smallSize: 6,
        largeSize: 16,
        textStyle: AppTypography.textTheme.labelSmall?.copyWith(
          color: cs.onError,
          fontWeight: AppTypography.bold,
        ),
        textColor: cs.onError,
        backgroundColor: cs.error,
      );

  // ── Expansion Tile ────────────────────────────────────────────────────

  static ExpansionTileThemeData _expansionTileTheme(ColorScheme cs) =>
      ExpansionTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
        collapsedShape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
        clipBehavior: Clip.antiAlias,
        iconColor: cs.onSurfaceVariant,
        collapsedIconColor: cs.onSurfaceVariant,
        textColor: cs.onSurface,
        collapsedTextColor: cs.onSurface,
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        childrenPadding: EdgeInsets.zero,
        expandedAlignment: Alignment.centerLeft,
      );

  // ── Tab Bar ───────────────────────────────────────────────────────────

  static TabBarThemeData _tabBarTheme(ColorScheme cs) => TabBarThemeData(
        labelColor: cs.primary,
        unselectedLabelColor: cs.onSurfaceVariant,
        indicatorColor: cs.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: cs.outlineVariant,
        labelStyle: AppTypography.textTheme.labelLarge?.copyWith(
          fontWeight: AppTypography.semiBold,
        ),
        unselectedLabelStyle: AppTypography.textTheme.labelLarge?.copyWith(
          fontWeight: AppTypography.medium,
        ),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return cs.primary.withValues(alpha: AppOpacity.hover);
          }
          return null;
        }),
      );

  // ── Search Bar ────────────────────────────────────────────────────────

  static SearchBarThemeData _searchBarTheme(ColorScheme cs) =>
      SearchBarThemeData(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        ),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
        textStyle: WidgetStatePropertyAll(
          AppTypography.textTheme.bodyLarge,
        ),
        hintStyle: WidgetStatePropertyAll(
          AppTypography.textTheme.bodyLarge?.copyWith(
            color: cs.onSurfaceVariant.withValues(alpha: AppOpacity.hintText),
          ),
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundColor: WidgetStatePropertyAll(cs.surfaceContainerHigh),
      );

  // ── Date Picker ───────────────────────────────────────────────────────

  static DatePickerThemeData _datePickerTheme(ColorScheme cs) =>
      DatePickerThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgRadius),
        elevation: AppElevations.xl,
        headerBackgroundColor: cs.primaryContainer,
        headerForegroundColor: cs.onPrimaryContainer,
        headerHeadlineStyle: AppTypography.textTheme.headlineMedium,
        headerHelpStyle: AppTypography.textTheme.bodySmall,
        dayShape: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return RoundedRectangleBorder(
              borderRadius: AppRadius.fullRadius,
            );
          }
          return null;
        }),
        dayOverlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered)) {
            return cs.primary.withValues(alpha: AppOpacity.press);
          }
          return null;
        }),
        todayBorder: BorderSide(color: cs.primary),
        yearBackgroundColor: WidgetStatePropertyAll(cs.primaryContainer),
      );

  // ── Time Picker ───────────────────────────────────────────────────────

  static TimePickerThemeData _timePickerTheme(ColorScheme cs) =>
      TimePickerThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgRadius),
        elevation: AppElevations.xl,
        dialBackgroundColor: cs.surfaceContainerHighest,
        dialHandColor: cs.primary,
        dialTextColor: cs.onSurface,
        dialTextStyle: AppTypography.textTheme.bodyLarge,
        hourMinuteColor: cs.surface,
        hourMinuteTextColor: cs.onSurface,
        hourMinuteTextStyle: AppTypography.textTheme.headlineLarge,
        dayPeriodColor: Colors.transparent,
        dayPeriodTextColor: cs.onSurfaceVariant,
      );

  // ── Segmented Button ──────────────────────────────────────────────────

  static SegmentedButtonThemeData _segmentedButtonTheme(ColorScheme cs) =>
      SegmentedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullRadius),
        ),
      );
}
