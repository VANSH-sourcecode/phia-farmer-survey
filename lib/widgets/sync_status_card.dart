import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_elevation.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/widgets/sync_button.dart';
import 'package:provider/provider.dart';

class V2SyncStatusCard extends StatelessWidget {
  const V2SyncStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final connectivity = context.watch<ConnectivityProvider>();
    final syncProvider = context.watch<SyncProvider>();

    final iconColor = connectivity.isConnected
        ? theme.colorScheme.primary
        : theme.colorScheme.error;
    final iconBgColor = connectivity.isConnected
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.errorContainer;

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: isDark ? V2AppElevation.darkSoft : V2AppElevation.soft,
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: V2AppRadius.allLg,
        child: Padding(
          padding: V2AppSpacing.allMd,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: iconBgColor,
                child: Icon(
                  connectivity.isConnected
                      ? Icons.cloud_sync_rounded
                      : Icons.cloud_off_rounded,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: V2AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connectivity.isConnected ? 'Online' : 'Offline',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (syncProvider.lastSyncTime != null)
                      Text(
                        'Last sync: ${AppFormatters.timeAgo(syncProvider.lastSyncTime!)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              const SyncButton(),
            ],
          ),
        ),
      ),
    );
  }
}
