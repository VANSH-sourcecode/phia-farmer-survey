import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:phia_farmer_survey/services/sync_service.dart';
import 'package:phia_farmer_survey/services/connectivity_service.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// State management for synchronization status.
///
/// Listens to [SyncService] events and [ConnectivityService] changes,
/// exposing reactive properties that the UI can consume to display
/// sync progress, connectivity banners, and last-sync timestamps.
class SyncProvider extends ChangeNotifier {
  static const _tag = 'SyncProvider';

  bool _isSyncing = false;
  bool _isConnected = false;
  DateTime? _lastSyncTime;
  Map<String, int> _syncCounts = {};
  String? _lastSyncMessage;
  StreamSubscription<SyncEvent>? _syncSubscription;
  StreamSubscription<bool>? _connectivitySubscription;
  String? _currentUserId;

  /// Whether a sync operation is currently in progress.
  bool get isSyncing => _isSyncing;

  /// Current internet connectivity state.
  bool get isConnected => _isConnected;

  /// The last time synchronization completed successfully.
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Sync status counts: {'local': n, 'pending': n, 'synced': n, 'failed': n}.
  Map<String, int> get syncCounts => _syncCounts;

  /// The last sync event message (for UI status display).
  String? get lastSyncMessage => _lastSyncMessage;

  /// Number of surveys pending synchronization.
  int get pendingCount => (_syncCounts['pending'] ?? 0) + (_syncCounts['failed'] ?? 0);

  /// Whether there are surveys waiting to sync.
  bool get hasPendingSurveys => pendingCount > 0;

  /// Initializes the sync provider with the current user's ID.
  ///
  /// Subscribes to sync events and connectivity changes.
  void initialize(String userId) {
    _currentUserId = userId;
    _isConnected = ConnectivityService.instance.isConnected;
    _lastSyncTime = SyncService.instance.lastSyncTime;

    // Listen to sync events
    _syncSubscription = SyncService.instance.syncEventStream.listen(
      _handleSyncEvent,
    );

    // Listen to connectivity changes
    _connectivitySubscription = ConnectivityService.instance
        .connectivityStream
        .listen(_handleConnectivityChange);

    // Load initial sync counts
    refreshSyncCounts(userId);
  }

  /// Handles incoming sync events from the sync engine.
  void _handleSyncEvent(SyncEvent event) {
    switch (event.type) {
      case 'upload_start':
        _isSyncing = true;
        _lastSyncMessage = 'Uploading survey...';
        break;
      case 'upload_success':
        _lastSyncMessage = 'Survey synced successfully';
        break;
      case 'upload_failed':
        _lastSyncMessage = 'Sync failed: ${event.message ?? "Unknown error"}';
        break;
      case 'download_complete':
        _lastSyncMessage = event.message ?? 'Download complete';
        break;
      case 'sync_complete':
        _isSyncing = false;
        _lastSyncTime = DateTime.now();
        _lastSyncMessage = 'Sync complete';
        // Refresh counts after sync
        if (_currentUserId != null) {
          refreshSyncCounts(_currentUserId!);
        }
        break;
      case 'sync_error':
        _isSyncing = false;
        _lastSyncMessage = 'Sync error: ${event.message ?? "Unknown error"}';
        break;
      default:
        break;
    }
    notifyListeners();
  }

  /// Handles connectivity state changes.
  void _handleConnectivityChange(bool isConnected) {
    _isConnected = isConnected;
    if (isConnected) {
      _lastSyncMessage = 'Online — syncing...';
    } else {
      _lastSyncMessage = 'Offline — data saved locally';
    }
    notifyListeners();
  }

  /// Triggers a manual synchronization.
  Future<void> triggerManualSync() async {
    if (_isSyncing || _currentUserId == null) return;

    _isSyncing = true;
    _lastSyncMessage = 'Starting manual sync...';
    notifyListeners();

    try {
      // The SyncService will emit events to update state,
      // including setting _isSyncing back to false.
      await SyncService.instance.manualSync(_currentUserId!);
    } catch (e) {
      _lastSyncMessage = 'Manual sync failed: $e';
      _isSyncing = false; // Ensure isSyncing is reset on error
      AppLogger.error(_tag, 'Manual sync failed: $e');
      notifyListeners();
    }
  }

  /// Refreshes the sync status counts from the local database.
  Future<void> refreshSyncCounts(String userId) async {
    try {
      _syncCounts = await DatabaseService.instance.getSyncStatusCounts(userId);
      notifyListeners();
    } catch (e) {
      AppLogger.error(_tag, 'Failed to refresh sync counts: $e');
    }
  }

  @override
  void dispose() {
    _syncSubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
