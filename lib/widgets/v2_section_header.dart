import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class V2SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const V2SectionHeader({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: V2AppSpacing.md, top: V2AppSpacing.lg),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: V2AppSpacing.sm),
          Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
