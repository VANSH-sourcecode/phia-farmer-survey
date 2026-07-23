import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_elevation.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

/// Premium action tile for the dashboard's Quick Actions grid.
///
/// Icon-forward: a tinted rounded icon container on the left, bold title,
/// muted subtitle, and a chevron. Square-ish footprint with subtle elevation
/// and hairline separation so it reads as a confident action, not a list row.
class PremiumActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const PremiumActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: V2AppRadius.allXl,
        boxShadow: isDark ? V2AppElevation.darkSoft : V2AppElevation.soft,
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allXl,
        shape: RoundedRectangleBorder(
          borderRadius: V2AppRadius.allXl,
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: V2AppRadius.allXl,
          child: Padding(
            padding: V2AppSpacing.allMd,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                    borderRadius: V2AppRadius.allMd,
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: V2AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton placeholder matching [PremiumActionTile].
class PremiumActionTileSkeleton extends StatelessWidget {
  const PremiumActionTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.12);
    final highlight = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.06);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allXl,
      ),
      padding: V2AppSpacing.allMd,
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(color: base, borderRadius: V2AppRadius.allMd),
          ),
          const SizedBox(width: V2AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 110,
                  height: 14,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: V2AppRadius.allSm,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 160,
                  height: 12,
                  decoration: BoxDecoration(
                    color: highlight,
                    borderRadius: V2AppRadius.allSm,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
