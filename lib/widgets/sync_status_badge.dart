import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/models/sync_status.dart';

/// Compact badge displaying the synchronization status of a survey.
///
/// Shows a colored chip with an icon and label matching the
/// survey's current [SyncStatus].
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
    final status = SyncStatus.fromString(syncStatusString);

    if (compact) {
      return Chip(
        avatar: Icon(status.icon, size: 14, color: status.color),
        label: Text(
          status.displayName,
          style: TextStyle(
            color: status.color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: status.color.withValues(alpha: 0.08),
        side: BorderSide(color: status.color.withValues(alpha: 0.3)),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
    }

    return Chip(
      avatar: Icon(status.icon, size: 16, color: status.color),
      label: Text(
        status.displayName,
        style: TextStyle(
          color: status.color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: status.color.withValues(alpha: 0.08),
      side: BorderSide(color: status.color.withValues(alpha: 0.3)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
