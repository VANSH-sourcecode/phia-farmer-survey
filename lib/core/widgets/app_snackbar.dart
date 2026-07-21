import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_animations.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';

/// Semantic variant for [AppSnackbar].
enum SnackbarVariant {
  success,
  error,
  info,
  warning,
}

/// Reusable snackbar helper system.
///
/// Usage:
/// ```dart
/// AppSnackbar.success(context, 'Survey submitted successfully');
/// AppSnackbar.error(context, 'Failed to sync');
/// ```
class AppSnackbar {
  AppSnackbar._();

  /// Show a success snackbar.
  static void success(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
    _show(context, message, SnackbarVariant.success, actionLabel: actionLabel, onAction: onAction);
  }

  /// Show an error snackbar.
  static void error(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
    _show(context, message, SnackbarVariant.error, actionLabel: actionLabel, onAction: onAction);
  }

  /// Show an info snackbar.
  static void info(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
    _show(context, message, SnackbarVariant.info, actionLabel: actionLabel, onAction: onAction);
  }

  /// Show a warning snackbar.
  static void warning(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
    _show(context, message, SnackbarVariant.warning, actionLabel: actionLabel, onAction: onAction);
  }

  static void _show(
    BuildContext context,
    String message,
    SnackbarVariant variant, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final (Color bg, Color fg, IconData icon) = switch (variant) {
      SnackbarVariant.success => (AppColors.syncedColor, AppColors.white, Icons.check_circle_rounded),
      SnackbarVariant.error => (cs.error, cs.onError, Icons.error_rounded),
      SnackbarVariant.info => (AppColors.info, AppColors.white, Icons.info_rounded),
      SnackbarVariant.warning => (AppColors.warning, AppColors.white, Icons.warning_rounded),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                ),
              ),
            ],
          ),
          backgroundColor: bg,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
          duration: AppAnimations.snackbarDuration * 10, // 2 seconds visible
          action: actionLabel != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: fg.withValues(alpha: 0.85),
                  onPressed: onAction ?? () {},
                )
              : null,
        ),
      );
  }
}
