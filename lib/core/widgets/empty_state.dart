import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';

/// Reusable empty state placeholder.
///
/// Shows an optional [icon], [title], [description], and up to two
/// action buttons.
///
/// Usage:
/// ```dart
/// EmptyState(
///   icon: Icons.cloud_done,
///   title: 'All Synced!',
///   description: 'No surveys are waiting to be uploaded.',
///   primaryLabel: 'New Survey',
///   onPrimary: _createSurvey,
/// )
/// ```
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon,
    this.title,
    this.description,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  /// Icon displayed in a circular background. When null no icon is shown.
  final IconData? icon;

  /// Primary heading. When null the icon is full-width.
  final String? title;

  /// Secondary text below the title.
  final String? description;

  /// Label for the primary action button.
  final String? primaryLabel;

  /// Primary action callback.
  final VoidCallback? onPrimary;

  /// Label for the secondary action button.
  final String? secondaryLabel;

  /// Secondary action callback.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: theme.colorScheme.primary.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 24),
            ],
            if (title != null)
              Text(
                title!,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: AppTypography.semiBold,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (primaryLabel != null && onPrimary != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onPrimary,
                child: Text(primaryLabel!),
              ),
            ],
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
