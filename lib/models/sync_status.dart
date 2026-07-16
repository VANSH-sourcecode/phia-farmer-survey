import 'package:flutter/material.dart';

/// Represents the synchronization status of a survey.
enum SyncStatus {
  local,
  pending,
  syncing,
  synced,
  failed;

  /// Parse a string value to SyncStatus.
  static SyncStatus fromString(String value) {
    return SyncStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SyncStatus.local,
    );
  }
}

/// Extension providing display properties for SyncStatus.
extension SyncStatusExtension on SyncStatus {
  /// Human-readable display name.
  String get displayName {
    switch (this) {
      case SyncStatus.local:
        return 'Local Draft';
      case SyncStatus.pending:
        return 'Pending Sync';
      case SyncStatus.syncing:
        return 'Syncing...';
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.failed:
        return 'Sync Failed';
    }
  }

  /// Descriptive text for the status.
  String get description {
    switch (this) {
      case SyncStatus.local:
        return 'Draft saved locally. Not yet submitted.';
      case SyncStatus.pending:
        return 'Submitted and waiting for internet to sync.';
      case SyncStatus.syncing:
        return 'Currently uploading to the server.';
      case SyncStatus.synced:
        return 'Successfully synced with the server.';
      case SyncStatus.failed:
        return 'Sync failed. Will retry automatically.';
    }
  }

  /// Color associated with the status.
  Color get color {
    switch (this) {
      case SyncStatus.local:
        return Colors.grey;
      case SyncStatus.pending:
        return Colors.orange;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.synced:
        return const Color(0xFF2E7D32);
      case SyncStatus.failed:
        return Colors.red;
    }
  }

  /// Icon associated with the status.
  IconData get icon {
    switch (this) {
      case SyncStatus.local:
        return Icons.edit_note;
      case SyncStatus.pending:
        return Icons.cloud_upload_outlined;
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.synced:
        return Icons.cloud_done;
      case SyncStatus.failed:
        return Icons.cloud_off;
    }
  }
}
