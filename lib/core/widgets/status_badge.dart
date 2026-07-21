import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';

/// Variant for [StatusBadge].
enum BadgeVariant {
  success,
  warning,
  error,
  info,
  neutral,
}

/// A small coloured badge / pill for indicating state.
///
/// Usage:
/// ```dart
/// StatusBadge(variant: BadgeVariant.success, label: 'Synced')
/// StatusBadge(variant: BadgeVariant.error, label: 'Failed')
/// StatusBadge.dot(variant: BadgeVariant.warning)
/// ```
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.variant,
    required this.label,
    this.size = BadgeSize.small,
  });

  /// Dot-only variant (no text, just coloured circle).
  const StatusBadge.dot({
    super.key,
    required this.variant,
    this.size = BadgeSize.small,
  }) : label = null;

  final BadgeVariant variant;
  final String? label;
  final BadgeSize size;

  bool get _dot => label == null;

  @override
  Widget build(BuildContext context) {
    final c = _color(context);

    if (_dot) {
      return Container(
        width: size == BadgeSize.small ? 8 : 12,
        height: size == BadgeSize.small ? 8 : 12,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size == BadgeSize.small ? AppSpacing.xs : AppSpacing.sm,
        vertical: size == BadgeSize.small ? 2 : AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: AppRadius.fullRadius,
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Text(
        label ?? '',
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: c,
          fontWeight: AppTypography.semiBold,
          fontSize: size == BadgeSize.small ? 10 : 12,
        ),
      ),
    );
  }

  Color _color(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return switch (variant) {
      BadgeVariant.success => AppColors.syncedColor,
      BadgeVariant.warning => AppColors.warning,
      BadgeVariant.error => cs.error,
      BadgeVariant.info => AppColors.info,
      BadgeVariant.neutral => cs.onSurfaceVariant,
    };
  }
}

/// Predefined size for [StatusBadge].
enum BadgeSize { small, medium }
