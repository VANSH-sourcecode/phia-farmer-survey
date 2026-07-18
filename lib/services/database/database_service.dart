import 'package:sqflite/sqflite.dart';
import 'package:phia_farmer_survey/services/database/database_helper.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/utils/logger.dart';
import 'package:phia_farmer_survey/config/constants.dart';

/// High-level database operations service.
///
/// Provides typed CRUD helpers on top of [DatabaseHelper], covering surveys,
/// user profile caching, sync metadata, farmer duplicate detection, and
/// dashboard statistics.
class DatabaseService {
  // ---------------------------------------------------------------------------
  // Singleton
  // ---------------------------------------------------------------------------
  DatabaseService._();
  static DatabaseService? _instance;
  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  static const String _tag = 'DatabaseService';

  /// Convenience accessor for the underlying SQLite database.
  Future<Database> get _db async => DatabaseHelper.instance.database;

  // ===========================================================================
  // SURVEY CRUD
  // ===========================================================================

  /// Inserts a new survey record.
  Future<void> insertSurvey(SurveyModel survey) async {
    try {
      final db = await _db;
      await db.insert(
        'surveys',
        survey.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      AppLogger.info(_tag, 'Survey inserted: ${survey.surveyId}',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to insert survey ${survey.surveyId}: $e\n$stack',
      );
      rethrow;
    }
  }

  /// Updates an existing survey by its [surveyId].
  Future<void> updateSurvey(SurveyModel survey) async {
    try {
      final db = await _db;
      await db.update(
        'surveys',
        survey.toMap(),
        where: 'surveyId = ?',
        whereArgs: [survey.surveyId],
      );
      AppLogger.info(_tag, 'Survey updated: ${survey.surveyId}',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to update survey ${survey.surveyId}: $e\n$stack',
      );
      rethrow;
    }
  }

  /// Permanently deletes a survey record from the local database.
  Future<void> deleteSurveyLocal(String surveyId) async {
    try {
      final db = await _db;
      await db.delete(
        'surveys',
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      AppLogger.info(_tag, 'Survey deleted locally: $surveyId');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to delete survey $surveyId: $e\n$stack',
      );
    }
  }

  /// Retrieves a single survey by its [surveyId], or `null` if not found.
  Future<SurveyModel?> getSurveyById(String surveyId) async {
    try {
      final db = await _db;
      final results = await db.query(
        'surveys',
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      if (results.isEmpty) return null;
      return SurveyModel.fromMap(results.first);
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get survey $surveyId: $e\n$stack',
      );
      return null;
    }
  }

  /// Returns a filtered, paginated list of surveys for a given user.
  ///
  /// Supports optional filters for [status], [syncStatus], [village], and a
  /// free-text [searchQuery] that matches against farmerName, mobileNumber,
  /// and village columns.
  Future<List<SurveyModel>> getSurveysByUser(
    String userId, {
    String? status,
    String? syncStatus,
    String? village,
    String? searchQuery,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final db = await _db;

      final whereClauses = <String>['createdBy = ?', 'isDeleted = 0'];
      final whereArgs = <dynamic>[userId];

      if (status != null && status.isNotEmpty) {
        whereClauses.add('status = ?');
        whereArgs.add(status);
      }

      if (syncStatus != null && syncStatus.isNotEmpty) {
        whereClauses.add('syncStatus = ?');
        whereArgs.add(syncStatus);
      }

      if (village != null && village.isNotEmpty) {
        whereClauses.add('village = ?');
        whereArgs.add(village);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        whereClauses.add(
          '(farmerName LIKE ? OR mobileNumber LIKE ? OR village LIKE ?)',
        );
        final pattern = '%$searchQuery%';
        whereArgs.addAll([pattern, pattern, pattern]);
      }

      final results = await db.query(
        'surveys',
        where: whereClauses.join(' AND '),
        whereArgs: whereArgs,
        orderBy: 'createdAt DESC',
        limit: limit,
        offset: offset,
      );

      return results.map((row) => SurveyModel.fromMap(row)).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get surveys for user $userId: $e\n$stack',
      );
      return [];
    }
  }

  /// Returns draft surveys for a given user.
  Future<List<SurveyModel>> getDraftSurveys(String userId) async {
    try {
      final db = await _db;
      final results = await db.query(
        'surveys',
        where: 'createdBy = ? AND status = ? AND isDeleted = 0',
        whereArgs: [userId, 'draft'],
        orderBy: 'updatedAt DESC',
      );
      return results.map((row) => SurveyModel.fromMap(row)).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get draft surveys for $userId: $e\n$stack',
      );
      return [];
    }
  }

  /// Returns surveys pending synchronisation for a given user.
  Future<List<SurveyModel>> getPendingSyncSurveys(String userId) async {
    try {
      final db = await _db;
      final results = await db.query(
        'surveys',
        where:
            "createdBy = ? AND syncStatus IN ('pending','syncing','failed') AND isDeleted = 0",
        whereArgs: [userId],
        orderBy: 'createdAt ASC',
      );
      return results.map((row) => SurveyModel.fromMap(row)).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get pending sync surveys for $userId: $e\n$stack',
      );
      return [];
    }
  }

  /// Returns surveys eligible for synchronisation (submitted, not yet synced,
  /// and under the maximum retry threshold).
  Future<List<SurveyModel>> getSurveysToSync() async {
    try {
      final db = await _db;
      final results = await db.query(
        'surveys',
        where:
            "syncStatus IN ('pending','failed') AND status = 'submitted' "
            'AND isDeleted = 0 AND syncAttempts < ?',
        whereArgs: [AppConstants.syncRetryMaxAttempts],
        orderBy: 'createdAt ASC',
      );
      return results.map((row) => SurveyModel.fromMap(row)).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get surveys to sync: $e\n$stack',
      );
      return [];
    }
  }

  /// Returns the count of surveys matching optional filters for a user.
  Future<int> getSurveyCount(
    String userId, {
    String? status,
    String? syncStatus,
  }) async {
    try {
      final db = await _db;
      final whereClauses = <String>['createdBy = ?', 'isDeleted = 0'];
      final whereArgs = <dynamic>[userId];

      if (status != null && status.isNotEmpty) {
        whereClauses.add('status = ?');
        whereArgs.add(status);
      }
      if (syncStatus != null && syncStatus.isNotEmpty) {
        whereClauses.add('syncStatus = ?');
        whereArgs.add(syncStatus);
      }

      final result = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM surveys WHERE ${whereClauses.join(' AND ')}',
        whereArgs,
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get survey count for $userId: $e\n$stack',
      );
      return 0;
    }
  }

  /// Returns the total count of surveys (all users) matching optional filters.
  Future<int> getTotalSurveyCount({
    String? status,
    String? syncStatus,
  }) async {
    try {
      final db = await _db;
      final whereClauses = <String>['isDeleted = 0'];
      final whereArgs = <dynamic>[];

      if (status != null && status.isNotEmpty) {
        whereClauses.add('status = ?');
        whereArgs.add(status);
      }
      if (syncStatus != null && syncStatus.isNotEmpty) {
        whereClauses.add('syncStatus = ?');
        whereArgs.add(syncStatus);
      }

      final result = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM surveys WHERE ${whereClauses.join(' AND ')}',
        whereArgs,
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get total survey count: $e\n$stack',
      );
      return 0;
    }
  }

  /// Updates only the sync-related columns of a survey.
  Future<void> updateSyncStatus(
    String surveyId,
    String syncStatus, {
    String? error,
    String? photoUrl,
    String? photoStoragePath,
    DateTime? lastSyncedAt,
  }) async {
    try {
      final db = await _db;
      final values = <String, dynamic>{
        'syncStatus': syncStatus,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (error != null) values['lastSyncError'] = error;
      if (photoUrl != null) values['photoUrl'] = photoUrl;
      if (photoStoragePath != null) {
        values['photoStoragePath'] = photoStoragePath;
      }
      if (lastSyncedAt != null) {
        values['lastSyncedAt'] = lastSyncedAt.toIso8601String();
      }

      await db.update(
        'surveys',
        values,
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      AppLogger.debug(_tag, 'Sync status updated to "$syncStatus" for $surveyId',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to update sync status for $surveyId: $e\n$stack',
      );
    }
  }

  /// Marks a survey as submitted and queues it for sync.
  Future<void> markSurveyAsSubmitted(
    String surveyId,
    DateTime submittedAt,
  ) async {
    try {
      final db = await _db;
      await db.update(
        'surveys',
        {
          'status': 'submitted',
          'syncStatus': 'pending',
          'submittedAt': submittedAt.toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      AppLogger.info(_tag, 'Survey marked as submitted: $surveyId',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to mark survey as submitted $surveyId: $e\n$stack',
      );
    }
  }

  /// Soft-deletes a survey by setting [isDeleted] to 1.
  Future<void> markSurveyAsDeleted(String surveyId) async {
    try {
      final db = await _db;
      await db.update(
        'surveys',
        {
          'isDeleted': 1,
          'deletedAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      AppLogger.info(_tag, 'Survey marked as deleted: $surveyId',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to mark survey as deleted $surveyId: $e\n$stack',
      );
    }
  }

  /// Returns all surveys (admin-wide) with optional filters, ignoring the
  /// per-user `createdBy` restriction. Used by the admin "All Surveys" and
  /// export views. Soft-deleted records are excluded unless [includeDeleted]
  /// is set.
  Future<List<SurveyModel>> getAllSurveys({
    String? status,
    String? syncStatus,
    String? village,
    String? searchQuery,
    bool includeDeleted = false,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      final db = await _db;

      final whereClauses = <String>[];
      final whereArgs = <dynamic>[];

      if (!includeDeleted) {
        whereClauses.add('isDeleted = 0');
      }
      if (status != null && status.isNotEmpty) {
        whereClauses.add('status = ?');
        whereArgs.add(status);
      }
      if (syncStatus != null && syncStatus.isNotEmpty) {
        whereClauses.add('syncStatus = ?');
        whereArgs.add(syncStatus);
      }
      if (village != null && village.isNotEmpty) {
        whereClauses.add('village = ?');
        whereArgs.add(village);
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        whereClauses.add(
          '(farmerName LIKE ? OR mobileNumber LIKE ? OR village LIKE ?)',
        );
        final pattern = '%$searchQuery%';
        whereArgs.addAll([pattern, pattern, pattern]);
      }

      final results = await db.query(
        'surveys',
        where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
        orderBy: 'createdAt DESC',
        limit: limit,
        offset: offset,
      );

      return results.map((row) => SurveyModel.fromMap(row)).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get all surveys: $e\n$stack');
      return [];
    }
  }

  /// Returns the distinct list of villages present in the local surveys.
  Future<List<String>> getDistinctVillages() async {
    try {
      final db = await _db;
      final results = await db.rawQuery(
        'SELECT DISTINCT village FROM surveys WHERE isDeleted = 0 '
        'AND village IS NOT NULL AND village != "" ORDER BY village ASC',
      );
      return results
          .map((row) => (row['village'] as String?) ?? '')
          .where((v) => v.isNotEmpty)
          .toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get distinct villages: $e\n$stack');
      return [];
    }
  }

  /// Returns the distinct list of staff members (uid + display name) present
  /// in the local surveys, for use as an admin export/staff filter.
  Future<List<Map<String, String>>> getDistinctStaff() async {
    try {
      final db = await _db;
      final results = await db.rawQuery(
        'SELECT DISTINCT createdBy, createdByName FROM surveys '
        'WHERE isDeleted = 0 AND createdBy IS NOT NULL AND createdBy != "" '
        'ORDER BY createdByName ASC',
      );
      return results
          .map((row) => {
                'uid': (row['createdBy'] as String?) ?? '',
                'name': (row['createdByName'] as String?) ?? '',
              })
          .toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get distinct staff: $e\n$stack');
      return [];
    }
  }

  /// Returns soft-deleted surveys (recycle bin view), ordered by deletion time.
  Future<List<SurveyModel>> getDeletedSurveys({int limit = 100}) async {
    try {
      final db = await _db;
      final results = await db.query(
        'surveys',
        where: 'isDeleted = 1',
        orderBy: 'deletedAt DESC',
        limit: limit,
      );
      return results.map((row) => SurveyModel.fromMap(row)).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get deleted surveys: $e\n$stack');
      return [];
    }
  }

  /// Restores a soft-deleted survey by clearing the deletion flags.
  Future<void> restoreSurvey(String surveyId, String restoredBy) async {
    try {
      final db = await _db;
      await db.update(
        'surveys',
        {
          'isDeleted': 0,
          'deletedAt': null,
          'deletedBy': null,
          'updatedBy': restoredBy,
          'updatedByName': restoredBy,
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      AppLogger.info(_tag, 'Survey restored: $surveyId');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to restore survey $surveyId: $e\n$stack');
    }
  }

  /// Permanently removes a survey from the local database.
  Future<void> permanentlyDeleteSurvey(String surveyId) async {
    try {
      final db = await _db;
      await db.delete(
        'surveys',
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      // Remove the farmer index entry as well.
      await db.delete(
        'farmer_index',
        where: 'surveyId = ?',
        whereArgs: [surveyId],
      );
      AppLogger.info(_tag, 'Survey permanently deleted locally: $surveyId');
    } catch (e, stack) {
      AppLogger.error(
        _tag,
        'Failed to permanently delete survey $surveyId: $e\n$stack',
      );
    }
  }

  /// Upserts a survey that originated from the server.
  ///
  /// Uses INSERT OR REPLACE but preserves local-only fields (photoLocalPath)
  /// if the record already exists.
  Future<void> updateSurveyFromServer(SurveyModel serverSurvey) async {
    try {
      final db = await _db;

      // Attempt to preserve local-only data.
      final existing = await getSurveyById(serverSurvey.surveyId);
      final map = serverSurvey.toMap();

      if (existing != null) {
        // Keep local photo path if the server doesn't provide one.
        if ((map['photoLocalPath'] == null ||
                (map['photoLocalPath'] as String).isEmpty) &&
            existing.photoLocalPath != null &&
            existing.photoLocalPath!.isNotEmpty) {
          map['photoLocalPath'] = existing.photoLocalPath;
        }
      }

      map['syncStatus'] = 'synced';
      map['lastSyncedAt'] = DateTime.now().toIso8601String();

      await db.insert(
        'surveys',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      AppLogger.debug(_tag, 'Survey upserted from server: ${serverSurvey.surveyId}',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to upsert survey from server ${serverSurvey.surveyId}: $e\n$stack',
      );
    }
  }

  /// Returns a map of sync-status → count for a given user.
  Future<Map<String, int>> getSyncStatusCounts(String userId) async {
    try {
      final db = await _db;
      final results = await db.rawQuery(
        'SELECT syncStatus, COUNT(*) as cnt '
        'FROM surveys '
        'WHERE createdBy = ? AND isDeleted = 0 '
        'GROUP BY syncStatus',
        [userId],
      );

      final counts = <String, int>{};
      for (final row in results) {
        counts[row['syncStatus'] as String] = row['cnt'] as int;
      }
      return counts;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get sync status counts for $userId: $e\n$stack',
      );
      return {};
    }
  }

  // ===========================================================================
  // USER PROFILE
  // ===========================================================================

  /// Caches (inserts or replaces) the user profile in the local database.
  Future<void> cacheUserProfile(UserModel user) async {
    try {
      final db = await _db;
      final map = user.toMap();
      map['cachedAt'] = DateTime.now().toIso8601String();

      await db.insert(
        'user_profile',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      AppLogger.info(_tag, 'User profile cached: ${user.uid}');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to cache user profile: $e\n$stack',
      );
    }
  }

  /// Retrieves the cached user profile, or `null` if not found.
  Future<UserModel?> getCachedUserProfile(String uid) async {
    try {
      final db = await _db;
      final results = await db.query(
        'user_profile',
        where: 'uid = ?',
        whereArgs: [uid],
      );
      if (results.isEmpty) return null;
      return UserModel.fromMap(results.first);
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get cached user profile $uid: $e\n$stack',
      );
      return null;
    }
  }

  /// Removes all cached user profiles.
  Future<void> clearUserProfile() async {
    try {
      final db = await _db;
      await db.delete('user_profile');
      AppLogger.info(_tag, 'User profile cache cleared');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to clear user profile cache: $e\n$stack',
      );
    }
  }

  // ===========================================================================
  // SYNC METADATA
  // ===========================================================================

  /// Stores a key-value pair for sync metadata.
  Future<void> setSyncMetadata(String key, String value) async {
    try {
      final db = await _db;
      await db.insert(
        'sync_metadata',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to set sync metadata "$key": $e\n$stack',
      );
    }
  }

  /// Retrieves a sync metadata value by [key], or `null` if absent.
  Future<String?> getSyncMetadata(String key) async {
    try {
      final db = await _db;
      final results = await db.query(
        'sync_metadata',
        where: 'key = ?',
        whereArgs: [key],
      );
      if (results.isEmpty) return null;
      return results.first['value'] as String?;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get sync metadata "$key": $e\n$stack',
      );
      return null;
    }
  }

  // ===========================================================================
  // FARMER INDEX
  // ===========================================================================

  /// Upserts a farmer index entry for duplicate detection.
  Future<void> upsertFarmerIndex(
    String surveyId,
    String farmerName,
    String mobileNumber,
    String? aadhaarNumber,
    String village,
    String createdBy,
  ) async {
    try {
      final db = await _db;
      await db.insert(
        'farmer_index',
        {
          'surveyId': surveyId,
          'farmerName': farmerName,
          'mobileNumber': mobileNumber,
          'aadhaarNumber': aadhaarNumber,
          'village': village,
          'createdBy': createdBy,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to upsert farmer index for $surveyId: $e\n$stack',
      );
    }
  }

  /// Searches the farmer index for potential duplicates using mobile number,
  /// Aadhaar, farmer name + village as criteria (OR priority).
  ///
  /// [excludeSurveyId] omits the survey currently being edited so a draft does
  /// not match its own index entry (a self-match, not a true duplicate).
  Future<List<Map<String, dynamic>>> findDuplicateFarmers(
    String mobileNumber, {
    String? aadhaarNumber,
    String? farmerName,
    String? village,
    String? excludeSurveyId,
  }) async {
    try {
      final db = await _db;

      final orClauses = <String>['mobileNumber = ?'];
      final args = <dynamic>[mobileNumber];

      if (aadhaarNumber != null && aadhaarNumber.isNotEmpty) {
        orClauses.add('aadhaarNumber = ?');
        args.add(aadhaarNumber);
      }

      if (farmerName != null &&
          farmerName.isNotEmpty &&
          village != null &&
          village.isNotEmpty) {
        orClauses.add('(farmerName = ? AND village = ?)');
        args.addAll([farmerName, village]);
      }

      var where = orClauses.join(' OR ');
      if (excludeSurveyId != null && excludeSurveyId.isNotEmpty) {
        where = '($where) AND surveyId != ?';
        args.add(excludeSurveyId);
      }

      final results = await db.rawQuery(
        'SELECT * FROM farmer_index WHERE $where',
        args,
      );
      return results;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to find duplicate farmers: $e\n$stack',
      );
      return [];
    }
  }

  /// Batch-inserts farmer index entries inside a transaction.
  Future<void> batchInsertFarmerIndex(
    List<Map<String, dynamic>> entries,
  ) async {
    if (entries.isEmpty) return;
    try {
      final db = await _db;
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final entry in entries) {
          batch.insert(
            'farmer_index',
            entry,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        await batch.commit(noResult: true);
      });
      AppLogger.info(_tag, 'Batch inserted ${entries.length} farmer index entries',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to batch insert farmer index: $e\n$stack',
      );
    }
  }

  /// Removes all entries from the farmer index table.
  Future<void> clearFarmerIndex() async {
    try {
      final db = await _db;
      await db.delete('farmer_index');
      AppLogger.info(_tag, 'Farmer index cleared');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to clear farmer index: $e\n$stack',
      );
    }
  }

  // ===========================================================================
  // DASHBOARD STATS
  // ===========================================================================

  /// Returns aggregated dashboard statistics for a staff user.
  Future<Map<String, dynamic>> getStaffDashboardStats(String userId) async {
    try {
      final db = await _db;

      final total = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM surveys WHERE createdBy = ? AND isDeleted = 0',
            [userId],
          )) ??
          0;

      final drafts = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdBy = ? AND status = 'draft' AND isDeleted = 0",
            [userId],
          )) ??
          0;

      final submitted = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdBy = ? AND status = 'submitted' AND isDeleted = 0",
            [userId],
          )) ??
          0;

      final synced = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdBy = ? AND syncStatus = 'synced' AND isDeleted = 0",
            [userId],
          )) ??
          0;

      final pendingSync = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdBy = ? AND syncStatus IN ('pending','failed','syncing') AND isDeleted = 0",
            [userId],
          )) ??
          0;

      final today = DateTime.now();
      final todayStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final todayCount = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdBy = ? AND createdAt LIKE ? AND isDeleted = 0",
            [userId, '$todayStr%'],
          )) ??
          0;

      return {
        'total': total,
        'drafts': drafts,
        'submitted': submitted,
        'synced': synced,
        'pendingSync': pendingSync,
        'todayCount': todayCount,
      };
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get staff dashboard stats for $userId: $e\n$stack',
      );
      return {
        'total': 0,
        'drafts': 0,
        'submitted': 0,
        'synced': 0,
        'pendingSync': 0,
        'todayCount': 0,
      };
    }
  }

  /// Returns aggregated dashboard statistics for an admin user.
  Future<Map<String, dynamic>> getAdminDashboardStats() async {
    try {
      final db = await _db;
      final now = DateTime.now();

      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // Start of week (Monday)
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final weekStartStr =
          '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';

      // Start of month
      final monthStartStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-01';

      // Count only submitted surveys so this matches the admin "All Surveys"
      // view, which filters status = 'submitted' (drafts are private to
      // the creating staff member and must not surface to admins).
      final total = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE status = 'submitted' AND isDeleted = 0",
          )) ??
          0;

      final submitted = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE status = 'submitted' AND isDeleted = 0",
          )) ??
          0;

      final synced = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE syncStatus = 'synced' AND isDeleted = 0",
          )) ??
          0;

      final pendingSync = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE syncStatus IN ('pending','failed','syncing') AND isDeleted = 0",
          )) ??
          0;

      final failedSync = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE syncStatus = 'failed' AND isDeleted = 0",
          )) ??
          0;

      final todayCount = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdAt LIKE ? AND status = 'submitted' AND isDeleted = 0",
            ['$todayStr%'],
          )) ??
          0;

      final weekCount = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdAt >= ? AND status = 'submitted' AND isDeleted = 0",
            [weekStartStr],
          )) ??
          0;

      final monthCount = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM surveys WHERE createdAt >= ? AND status = 'submitted' AND isDeleted = 0",
            [monthStartStr],
          )) ??
          0;

      final staffCount = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(DISTINCT createdBy) FROM surveys WHERE isDeleted = 0',
          )) ??
          0;

      final villageCount = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(DISTINCT village) FROM surveys WHERE isDeleted = 0',
          )) ??
          0;

      return {
        'total': total,
        'submitted': submitted,
        'synced': synced,
        'pendingSync': pendingSync,
        'failedSync': failedSync,
        'todayCount': todayCount,
        'weekCount': weekCount,
        'monthCount': monthCount,
        'activeStaff': staffCount,
        'totalVillages': villageCount,
      };
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get admin dashboard stats: $e\n$stack',
      );
      return {
        'total': 0,
        'submitted': 0,
        'synced': 0,
        'pendingSync': 0,
        'failedSync': 0,
        'todayCount': 0,
        'weekCount': 0,
        'monthCount': 0,
        'activeStaff': 0,
        'totalVillages': 0,
      };
    }
  }

  /// Returns surveys grouped by village with counts.
  Future<List<Map<String, dynamic>>> getSurveysByVillage() async {
    try {
      final db = await _db;
      return await db.rawQuery(
        'SELECT village, COUNT(*) as count '
        'FROM surveys '
        'WHERE isDeleted = 0 '
        'GROUP BY village '
        'ORDER BY count DESC',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get surveys by village: $e\n$stack',
      );
      return [];
    }
  }

  /// Returns surveys grouped by staff member with counts.
  Future<List<Map<String, dynamic>>> getSurveysByStaff() async {
    try {
      final db = await _db;
      return await db.rawQuery(
        'SELECT createdBy, createdByName, COUNT(*) as count '
        'FROM surveys '
        'WHERE isDeleted = 0 '
        'GROUP BY createdBy, createdByName '
        'ORDER BY count DESC',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get surveys by staff: $e\n$stack',
      );
      return [];
    }
  }

  // ===========================================================================
  // PHOTO CLEANUP
  // ===========================================================================

  /// Returns local photo paths for synced surveys older than [retentionDays].
  Future<List<String>> getCleanablePhotoPaths(int retentionDays) async {
    try {
      final db = await _db;
      final cutoff =
          DateTime.now().subtract(Duration(days: retentionDays)).toIso8601String();

      final results = await db.rawQuery(
        'SELECT photoLocalPath FROM surveys '
        "WHERE syncStatus = 'synced' "
        'AND photoLocalPath IS NOT NULL '
        "AND photoLocalPath != '' "
        'AND photoUrl IS NOT NULL '
        "AND photoUrl != '' "
        'AND lastSyncedAt < ?',
        [cutoff],
      );

      return results
          .map((row) => row['photoLocalPath'] as String)
          .where((p) => p.isNotEmpty)
          .toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to get cleanable photo paths: $e\n$stack',
      );
      return [];
    }
  }
}
