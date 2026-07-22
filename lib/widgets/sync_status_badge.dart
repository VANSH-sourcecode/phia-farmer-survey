import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/models/sync_status.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:provider/provider.dart';

class SyncStatusBadge extends StatelessWidget {
  final String syncStatusString;
  final bool compact;

  const SyncStatusBadge({
    super.key,
    required this.syncStatusString,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = SyncStatus.fromString(syncStatusString);

    Color color;
    Color onColor;
    switch (status) {
      case SyncStatus.synced:
        color = theme.colorScheme.primaryContainer;
        onColor = theme.colorScheme.onPrimaryContainer;
        break;
      case SyncStatus.pending:
        color = theme.colorScheme.secondaryContainer;
        onColor = theme.colorScheme.onSecondaryContainer;
        break;
      case SyncStatus.failed:
        color = theme.colorScheme.errorContainer;
        onColor = theme.colorScheme.onErrorContainer;
        break;
      case SyncStatus.syncing:
        color = theme.colorScheme.tertiaryContainer;
        onColor = theme.colorScheme.onTertiaryContainer;
        break;
      case SyncStatus.local:
        color = theme.colorScheme.tertiaryContainer;
        onColor = theme.colorScheme.onTertiaryContainer;
        break;
    }

    return Chip(
      avatar: Icon(status.icon, size: compact ? 14 : 16, color: onColor),
      label: Text(
        status.displayName,
        style: theme.textTheme.labelSmall?.copyWith(color: onColor),
      ),
      backgroundColor: color,
      side: BorderSide.none,
      padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class HeaderSyncBadge extends StatelessWidget {
  const HeaderSyncBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final syncProvider = context.watch<SyncProvider>();
    if (syncProvider.isSyncing) {
      return const SyncStatusBadge(syncStatusString: 'Pending', compact: true);
    }
    if (syncProvider.hasPendingSurveys) {
      return SyncStatusBadge(
        syncStatusString: 'Pending',
        compact: true,
      );
    }
    if (syncProvider.lastSyncTime != null) {
      return const SyncStatusBadge(
        syncStatusString: 'Synced',
        compact: true,
      );
    }
    return const SizedBox.shrink();
  }
}
