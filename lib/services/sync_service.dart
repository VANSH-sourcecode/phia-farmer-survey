import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:phia_farmer_survey/services/database/database_helper.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/services/connectivity_service.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

// =============================================================================
// Sync Event
// =============================================================================

/// Describes a discrete sync lifecycle event that consumers can react to.
class SyncEvent {
  final String? surveyId;
  final String type;
  final String? message;

  const SyncEvent({
    this.surveyId,
    required this.type,
    this.message,
  });

  @override
  String toString() =>
      'SyncEvent(type: $type, surveyId: $surveyId, message: $message)';
}

// =============================================================================
// Sync Service
// =============================================================================

/// The core bidirectional sync engine.
///
/// Responsibilities:
/// - Periodic & connectivity-triggered sync
  /// 1. Upload local surveys (with photo) -> Firestore + Cloud Storage
  /// 2. Download server-side changes -> local SQLite
/// - Exponential-backoff retry for failed uploads
class SyncService {
  // ---------------------------------------------------------------------------
  // Singleton
  // ---------------------------------------------------------------------------
  SyncService._();
  static SyncService? _instance;
  static SyncService get instance {
    _instance ??= SyncService._();
    return _instance!;
  }

  // ---------------------------------------------------------------------------
  // Constants & State
  // ---------------------------------------------------------------------------
  static const String _tag = 'SyncService';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool _isSyncing = false;
  Timer? _periodicSyncTimer;
  DateTime? _lastSyncTime;
  String? _currentUserId;
  StreamSubscription<bool>? _connectivitySubscription;

  final StreamController<SyncEvent> _syncEventController =
      StreamController<SyncEvent>.broadcast();

  /// A broadcast stream of [SyncEvent]s for UI / state management consumers.
  Stream<SyncEvent> get syncEventStream => _syncEventController.stream;

  /// Whether a sync operation is currently in progress.
  bool get isSyncing => _isSyncing;

  /// The timestamp of the last successful full sync, or `null`.
  DateTime? get lastSyncTime => _lastSyncTime;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  /// Starts the sync engine for the given [userId].
  ///
  /// Sets up a periodic timer and a connectivity listener that triggers a full
  /// sync whenever the device comes back online.
  void initialize(String userId) {
    _currentUserId = userId;

    // Cancel any pre-existing timer / subscription.
    _periodicSyncTimer?.cancel();
    _connectivitySubscription?.cancel();

    // Periodic sync.
    _periodicSyncTimer = Timer.periodic(
      const Duration(minutes: AppConstants.periodicSyncIntervalMinutes),
      (_) => performFullSync(),
    );

    // React to connectivity changes.
    _connectivitySubscription =
        ConnectivityService.instance.connectivityStream.listen((isOnline) {
      if (isOnline) {
        AppLogger.info(_tag, 'Device came online - triggering full sync',
        );
        performFullSync();
      }
    });

    AppLogger.info(_tag, 'Sync service initialized for user $userId '
          '(interval: ${AppConstants.periodicSyncIntervalMinutes} min)',
    );

    // Kick off an initial sync.
    performFullSync();
  }

  // ---------------------------------------------------------------------------
  // Full Sync
  // ---------------------------------------------------------------------------

  /// Executes a complete bidirectional sync cycle:
  /// 1. Upload pending local surveys -> Firestore.
  /// 2. Download server-side changes -> local SQLite.
  Future<void> performFullSync({String? userId}) async {
    final effectiveUserId = userId ?? _currentUserId;
    if (effectiveUserId == null) {
      AppLogger.warning(_tag, 'Skipping sync - no user ID available');
      return;
    }

    if (!ConnectivityService.instance.isConnected) {
      AppLogger.debug(_tag, 'Skipping sync - device offline');
      return;
    }
    if (_isSyncing) {
      AppLogger.debug(_tag, 'Skipping sync - already in progress');
      return;
    }

    _isSyncing = true;
    _emitEvent(type: 'sync_started');

    try {
      await _uploadPendingSurveys(effectiveUserId);
      await _downloadServerChanges(effectiveUserId); // Correctly call download
      _lastSyncTime = DateTime.now();

      // Persist the last sync time.
      await DatabaseService.instance.setSyncMetadata(
        'lastFullSyncAt',
        _lastSyncTime!.toIso8601String(),
      );

      AppLogger.info(_tag, 'Full sync completed successfully');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Full sync failed: $e\n$stack',
      );
      _emitEvent(type: 'sync_error', message: e.toString());
    } finally {
      _isSyncing = false;
      _emitEvent(type: 'sync_complete');
    }
  }

  // ---------------------------------------------------------------------------
  // Upload
  // ---------------------------------------------------------------------------

  Future<void> _uploadPendingSurveys(String userId) async {
    final dbService = DatabaseService.instance;
    final surveys = await dbService.getSurveysToSync(userId);

    if (surveys.isEmpty) {
      AppLogger.debug(_tag, 'No surveys to upload');
      return;
    }

    AppLogger.info(_tag, 'Uploading ${surveys.length} pending survey(s)',
    );

    for (final survey in surveys) {
      await _uploadSingleSurvey(survey);
    }

    // After all uploads, update the user's Firestore profile with counts.
    await _updateUserSurveyCounts(userId);
  }

  Future<void> _uploadSingleSurvey(SurveyModel survey) async {
    final dbService = DatabaseService.instance;

    try {
      // Mark as syncing.
      await dbService.updateSyncStatus(survey.surveyId, 'syncing');
      _emitEvent(type: 'upload_start', surveyId: survey.surveyId);

      // Firestore document FIRST.
      // Write the survey data before the optional photo so a photo-upload
      // failure (e.g. Storage rules not yet deployed) can never orphan the
      // survey data in local "Pending" -- the document is already safe.
      final firestoreData = survey.toFirestore();
      firestoreData['lastSyncedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('surveys')
          .doc(survey.surveyId)
          .set(firestoreData, SetOptions(merge: true));

      String? uploadedPhotoUrl = survey.photoUrl;
      String? uploadedPhotoStoragePath = survey.photoStoragePath;

      // Photo upload (best-effort).
      // A photo failure must NOT block the survey's data sync: the Firestore
      // document above is already written, so we catch the real exception,
      // log it verbatim, and keep the survey synced. The survey stays in
      // "Pending/Failed Sync" only when the data document itself fails.
      if (survey.photoLocalPath != null &&
          survey.photoLocalPath!.isNotEmpty &&
          (survey.photoUrl == null || survey.photoUrl!.isEmpty)) {
        final localFile = File(survey.photoLocalPath!);
        if (await localFile.exists()) {
          final storagePath =
              'surveys/${survey.surveyId}/farmer_photo.jpg';
          try {
            final ref = _storage.ref(storagePath);

            AppLogger.debug(_tag, 'Uploading photo for ${survey.surveyId}');

            await ref.putFile(
              localFile,
              SettableMetadata(contentType: 'image/jpeg'),
            );

            uploadedPhotoUrl = await ref.getDownloadURL();
            uploadedPhotoStoragePath = storagePath;

            // Persist photo URLs locally.
            await dbService.updateSyncStatus(
              survey.surveyId,
              'syncing',
              photoUrl: uploadedPhotoUrl,
              photoStoragePath: uploadedPhotoStoragePath,
            );

            AppLogger.info(_tag, 'Photo uploaded for ${survey.surveyId}');
          } catch (photoErr, photoStack) {
            // Log the ACTUAL exception (e.g. storage/unauthorized when
            // Storage rules are not yet deployed) instead of swallowing it.
            AppLogger.error(_tag,
                'Photo upload failed for ${survey.surveyId} (survey data already synced): $photoErr\n$photoStack');
            await dbService.updateSyncStatus(
              survey.surveyId,
              'syncing',
              error: 'Photo upload failed: $photoErr',
            );
          }
        } else {
          AppLogger.warning(_tag, 'Local photo file not found for ${survey.surveyId}: '
                '${survey.photoLocalPath}');
        }
      }


      // Mark synced locally.
      await dbService.updateSyncStatus(
        survey.surveyId,
        'synced',
        lastSyncedAt: DateTime.now(),
        photoUrl: uploadedPhotoUrl,
        photoStoragePath: uploadedPhotoStoragePath,
      );

      _emitEvent(type: 'upload_success', surveyId: survey.surveyId);

      AppLogger.info(_tag, 'Survey uploaded successfully: ${survey.surveyId}',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to upload survey ${survey.surveyId}: $e\n$stack',
      );

      // Read current attempts.
      final currentSurvey =
          await dbService.getSurveyById(survey.surveyId);
      final currentAttempts = (currentSurvey?.syncAttempts ?? 0) + 1;

      await dbService.updateSyncStatus(
        survey.surveyId,
        'failed',
        error: e.toString(),
      );

      // Increment syncAttempts manually.
      final db = await DatabaseHelper.instance.database;
      await db.rawUpdate(
        'UPDATE surveys SET syncAttempts = ? WHERE surveyId = ?',
        [currentAttempts, survey.surveyId],
      );

      _emitEvent(
        type: 'upload_failed',
        surveyId: survey.surveyId,
        message: e.toString(),
      );

      // Schedule retry if under the threshold.
      if (currentAttempts < AppConstants.syncRetryMaxAttempts) {
        _scheduleRetry(survey.surveyId, currentAttempts);
      }
    }
  }

  Future<void> _updateUserSurveyCounts(String userId) async {
    try {
      final dbService = DatabaseService.instance;
      final syncCounts =
          await dbService.getSyncStatusCounts(userId);
      final total = syncCounts.values.fold<int>(0, (a, b) => a + b);
      final pending = (syncCounts['pending'] ?? 0) +
          (syncCounts['failed'] ?? 0) +
          (syncCounts['syncing'] ?? 0);

      await _firestore.collection('users').doc(userId).set(
        {
          'totalSurveys': total,
          'pendingSyncCount': pending,
          'lastSyncAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      AppLogger.error(_tag, 'Failed to update user survey counts: $e',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Download
  // ---------------------------------------------------------------------------

  Future<void> _downloadServerChanges(String userId) async {
    final dbService = DatabaseService.instance;

    try {
      // Retrieve the last download timestamp (default to epoch).
      final lastDownloadStr =
          await dbService.getSyncMetadata('lastDownloadTimestamp');
      final lastDownload = lastDownloadStr != null
          ? DateTime.tryParse(lastDownloadStr) ??
              DateTime.fromMillisecondsSinceEpoch(0)
          : DateTime.fromMillisecondsSinceEpoch(0);

      final lastDownloadTimestamp = Timestamp.fromDate(lastDownload);

      AppLogger.info(_tag, 'Downloading server changes since $lastDownload',
      );

      final querySnapshot = await _firestore
          .collection('surveys')
          .where('createdBy', isEqualTo: userId)
          .where('updatedAt', isGreaterThan: lastDownloadTimestamp)
          .orderBy('updatedAt', descending: false) // Ensure correct ordering
          .get();

      if (querySnapshot.docs.isEmpty) {
        AppLogger.debug(_tag, 'No server changes to download');
        return;
      }

      AppLogger.info(_tag, 'Downloaded ${querySnapshot.docs.length} survey(s) from server',
      );

      DateTime latestTimestamp = lastDownload;

      for (final doc in querySnapshot.docs) {
        try {
          final serverSurvey = SurveyModel.fromFirestore(
            doc.data(),
            doc.id,
          );

          if (serverSurvey.isDeleted == true) {
            await dbService.markSurveyAsDeleted(serverSurvey.surveyId);
          } else {
            await dbService.updateSurveyFromServer(serverSurvey);
          }

          // Track the latest timestamp.
          if (serverSurvey.updatedAt.isAfter(latestTimestamp)) {
            latestTimestamp = serverSurvey.updatedAt;
          }
        } catch (e) {
          AppLogger.error(_tag, 'Failed to process server survey ${doc.id}: $e',
          );
        }
      }

      // Persist the new watermark.
      await dbService.setSyncMetadata(
        'lastDownloadTimestamp',
        latestTimestamp.toIso8601String(),
      );

      _emitEvent(
        type: 'download_complete',
        message: '${querySnapshot.docs.length} survey(s) downloaded',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to download server changes: $e\n$stack',
      );
      _emitEvent(type: 'download_failed', message: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Manual Sync
  // ---------------------------------------------------------------------------

  /// Resets all failed surveys back to pending and triggers a full sync.
  Future<void> manualSync(String userId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.rawUpdate(
        "UPDATE surveys SET syncStatus = 'pending', lastSyncError = NULL, syncAttempts = 0 "
        "WHERE syncStatus = 'failed' AND isDeleted = 0 AND createdBy = ?",
        [userId],
      );
    AppLogger.info(_tag, 'Manual sync triggered - failed surveys reset to pending',
      );

      // Explicitly pass userId to ensure correct context
      await performFullSync(userId: userId);
    } catch (e, stack) {
      AppLogger.error(_tag, 'Manual sync failed: $e\n$stack',
      );
      _emitEvent(type: 'sync_error', message: 'Manual sync failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Retry Logic
  // ---------------------------------------------------------------------------

  /// Schedules a delayed retry for a single survey using exponential backoff.
  void _scheduleRetry(String surveyId, int currentAttempts) {
    final delaySeconds = min(pow(2, currentAttempts).toInt(), 32);
    AppLogger.info(_tag, 'Scheduling retry for $surveyId in ${delaySeconds}s '
          '(attempt $currentAttempts/${AppConstants.syncRetryMaxAttempts})',
    );

    Future.delayed(
      Duration(seconds: delaySeconds),
      () => _retrySingleSurvey(surveyId),
    );
  }

  /// Retries uploading a single survey if it is still in a retryable state.
  Future<void> _retrySingleSurvey(String surveyId) async {
    if (_isSyncing) {
      AppLogger.debug(_tag, 'Retry skipped for $surveyId — full sync in progress');
      return;
    }
    if (!ConnectivityService.instance.isConnected) {
    AppLogger.debug(_tag, 'Retry skipped for $surveyId - device offline',
      );
      return;
    }

    try {
      final survey =
          await DatabaseService.instance.getSurveyById(surveyId);
      if (survey == null) return;

      if (survey.syncStatus == 'failed' || survey.syncStatus == 'pending') {
        AppLogger.info(_tag, 'Retrying upload for survey $surveyId',
        );
        await _uploadSingleSurvey(survey);
      }
    } catch (e, stack) {
      AppLogger.error(_tag, 'Retry failed for survey $surveyId: $e\n$stack',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Remote (server-side) mutations
  // ---------------------------------------------------------------------------

  /// Soft-deletes a survey on the server by setting [isDeleted] flags.
  ///
  /// Keeps the local record in sync with the server so a subsequent download
  /// sync does not re-surface it.
  Future<bool> deleteSurveyRemotely(
    String surveyId, {
    required String deletedBy,
  }) async {
    try {
      await _firestore.collection('surveys').doc(surveyId).set(
        {
          'isDeleted': true,
          'deletedAt': FieldValue.serverTimestamp(),
          'deletedBy': deletedBy,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      AppLogger.info(_tag, 'Survey soft-deleted on server: $surveyId');
      return true;
    } catch (e) {
      AppLogger.error(_tag, 'Failed to delete survey remotely $surveyId: $e');
      return false;
    }
  }

  /// Restores a survey on the server by clearing the deletion flags.
  Future<bool> restoreSurveyRemotely(
    String surveyId, {
    required String restoredBy,
  }) async {
    try {
      await _firestore.collection('surveys').doc(surveyId).set(
        {
          'isDeleted': false,
          'deletedAt': null,
          'deletedBy': null,
          'updatedBy': restoredBy,
          'updatedByName': restoredBy,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      AppLogger.info(_tag, 'Survey restored on server: $surveyId');
      return true;
    } catch (e) {
      AppLogger.error(_tag, 'Failed to restore survey remotely $surveyId: $e');
      return false;
    }
  }

  /// Permanently deletes a survey document and its photo from the server.
  ///
  /// [photoStoragePath] is optional; when provided the photo is deleted from
  /// Firebase Storage first.
  Future<bool> permanentlyDeleteSurveyRemotely(
    String surveyId, {
    String? photoStoragePath,
  }) async {
    try {
      if (photoStoragePath != null && photoStoragePath.isNotEmpty) {
        try {
          await _storage.ref(photoStoragePath).delete();
        } on FirebaseException catch (e) {
          if (e.code != 'object-not-found') rethrow;
        }
      }
      await _firestore.collection('surveys').doc(surveyId).delete();
      AppLogger.info(_tag, 'Survey permanently deleted on server: $surveyId');
      return true;
    } catch (e) {
      AppLogger.error(
        _tag,
        'Failed to permanently delete survey remotely $surveyId: $e',
      );
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _emitEvent({
    required String type,
    String? surveyId,
    String? message,
  }) {
    if (!_syncEventController.isClosed) {
      _syncEventController.add(SyncEvent(
        type: type,
        surveyId: surveyId,
        message: message,
      ));
    }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Tears down all timers, subscriptions, and stream controllers.
  void dispose() {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = null;
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _syncEventController.close();
    _currentUserId = null;
    _instance = null;
    AppLogger.info(_tag, 'Sync service disposed');
  }
}
