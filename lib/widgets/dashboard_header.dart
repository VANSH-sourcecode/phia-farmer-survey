import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/widgets/sync_status_badge.dart';
import 'package:provider/provider.dart';

class DashboardHeader extends StatelessWidget {
  final String displayName;

  const DashboardHeader({super.key, required this.displayName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = (displayName.isNotEmpty ? displayName[0] : 'S').toUpperCase();

    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            initial,
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
          ),
        ),
        const SizedBox(width: V2AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome,',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Text(
                displayName,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: V2AppSpacing.md),
        const SyncStatusBadge(),
      ],
    );
  }
}
