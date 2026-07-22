import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_elevation.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class V2QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const V2QuickActionTile({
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

    return Padding(
      padding: const EdgeInsets.only(bottom: V2AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: isDark ? V2AppElevation.darkSoft : V2AppElevation.soft,
        ),
        child: Material(
          color: theme.cardColor,
          borderRadius: V2AppRadius.allMd,
          child: InkWell(
            onTap: onTap,
            borderRadius: V2AppRadius.allMd,
            child: Padding(
              padding: V2AppSpacing.allMd,
              child: Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: V2AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant),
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
      ),
    );
  }
}
