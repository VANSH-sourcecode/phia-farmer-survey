import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';

/// Severity variant for [AppDialog].
enum DialogVariant {
  /// Default — no special colouring.
  normal,

  /// Warning — amber/ orange accents.
  warning,

  /// Danger — red accents.
  danger,
}

/// Reusable confirmation / alert dialog.
///
/// Usage:
/// ```dart
/// final confirmed = await AppDialog.show<bool>(
///   context,
///   title: 'Delete Survey',
///   description: 'This action cannot be undone.',
///   variant: DialogVariant.danger,
///   confirmLabel: 'Delete',
/// );
/// ```
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    this.description,
    this.confirmLabel = 'Confirm',
    this.onConfirm,
    this.cancelLabel = 'Cancel',
    this.onCancel,
    this.variant = DialogVariant.normal,
    this.icon,
    this.loading = false,
  });

  final String title;
  final String? description;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String cancelLabel;
  final VoidCallback? onCancel;
  final DialogVariant variant;
  final IconData? icon;
  final bool loading;

  /// Shows the dialog and returns `true` if confirmed, `false` otherwise.
  static Future<bool> show({
    required BuildContext context,
    required String title,
    String? description,
    String confirmLabel = 'Confirm',
    VoidCallback? onConfirm,
    String cancelLabel = 'Cancel',
    DialogVariant variant = DialogVariant.normal,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppDialog(
        title: title,
        description: description,
        confirmLabel: confirmLabel,
        onConfirm: () => Navigator.of(context).pop(true),
        cancelLabel: cancelLabel,
        onCancel: () => Navigator.of(context).pop(false),
        variant: variant,
        icon: icon,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = switch (variant) {
      DialogVariant.normal => theme.colorScheme.primary,
      DialogVariant.warning => AppColors.warning,
      DialogVariant.danger => theme.colorScheme.error,
    };

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgRadius),
      icon: icon != null
          ? Icon(icon, size: 40, color: accentColor)
          : null,
      title: Text(
        title,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: AppTypography.semiBold,
        ),
        textAlign: TextAlign.center,
      ),
      content: description != null
          ? Text(
              description!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            )
          : null,
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        TextButton(
          onPressed: onCancel,
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: loading ? null : onConfirm,
          style: variant == DialogVariant.danger
              ? FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                )
              : variant == DialogVariant.warning
                  ? FilledButton.styleFrom(
                      backgroundColor: AppColors.warning,
                      foregroundColor: AppColors.white,
                    )
                  : null,
          child: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(confirmLabel),
        ),
      ],
    );
  }
}
