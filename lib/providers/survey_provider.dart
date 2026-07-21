import 'package:flutter/foundation.dart';
import 'package:phia_farmer_survey/models/admin_dashboard_stats.dart';
import 'package:phia_farmer_survey/models/staff_dashboard_stats.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/services/sync_service.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// State management for survey operations.
///
/// Provides reactive lists of surveys, dashboard statistics, and
/// CRUD operations that automatically update listeners.
class SurveyProvider extends ChangeNotifier {
  static const _tag = 'SurveyProvider';

  List<SurveyModel> _surveys = [];
  List<SurveyModel> _draftSurveys = [];
  List<SurveyModel> _pendingSyncSurveys = [];
  bool _isLoading = false;
  String? _error;
  Map<String, int> _syncCounts = {};
  StaffDashboardStats? _staffDashboardStats;
  AdminDashboardStats? _adminDashboardStats;

  /// All surveys for the current view.
  List<SurveyModel> get surveys => _surveys;

  /// Draft surveys only.
  List<SurveyModel> get draftSurveys => _draftSurveys;

  /// Surveys pending sync.
  List<SurveyModel> get pendingSyncSurveys => _pendingSyncSurveys;

  /// Whether a data operation is in progress.
  bool get isLoading => _isLoading;

  /// Last error message, if any.
  String? get error => _error;

  /// Sync status counts: {'local': n, 'pending': n, 'synced': n, 'failed': n}.
  Map<String, int> get syncCounts => _syncCounts;

  /// Staff dashboard statistics.
  StaffDashboardStats get staffDashboardStats =>
      _staffDashboardStats ?? const StaffDashboardStats();

  /// Admin dashboard statistics.
  AdminDashboardStats get adminDashboardStats =>
      _adminDashboardStats ?? const AdminDashboardStats();

  /// Loads surveys for a specific user with optional filters.
  Future<void> loadSurveys(
    String userId, {
    String? status,
    String? syncStatus,
    String? village,
    String? searchQuery,
    int limit = 20,
    int offset = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _surveys = await DatabaseService.instance.getSurveysByUser(
        userId,
        status: status,
        syncStatus: syncStatus,
        village: village,
        searchQuery: searchQuery,
        limit: limit,
        offset: offset,
      );
    } catch (e) {
      _error = 'Failed to load surveys: $e';
      AppLogger.error(_tag, _error!);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Loads all surveys (admin view) with optional filters.
  Future<void> loadAllSurveys({
    String? status,
    String? syncStatus,
    String? village,
    String? searchQuery,
    int limit = 20,
    int offset = 0,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For admin, we pass an empty userId or use a different query
      // The database service handles this through getSurveysByUser
      // For admin view, we query without userId filter
      _surveys = await _loadAdminSurveys(
        status: status,
        syncStatus: syncStatus,
        village: village,
        searchQuery: searchQuery,
        limit: limit,
        offset: offset,
      );
    } catch (e) {
      _error = 'Failed to load surveys: $e';
      AppLogger.error(_tag, _error!);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Loads draft surveys for a user.
  Future<void> loadDraftSurveys(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _draftSurveys = await DatabaseService.instance.getDraftSurveys(userId);
    } catch (e) {
      _error = 'Failed to load drafts: $e';
      AppLogger.error(_tag, _error!);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Loads surveys pending synchronization.
  Future<void> loadPendingSyncSurveys(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _pendingSyncSurveys =
          await DatabaseService.instance.getPendingSyncSurveys(userId);
    } catch (e) {
      _error = 'Failed to load pending surveys: $e';
      AppLogger.error(_tag, _error!);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Loads staff dashboard statistics.
  Future<void> loadDashboardStats(String userId) async {
    try {
      _staffDashboardStats =
          await DatabaseService.instance.getStaffDashboardStats(userId);
      _syncCounts =
          await DatabaseService.instance.getSyncStatusCounts(userId);
      notifyListeners();
    } catch (e) {
      AppLogger.error(_tag, 'Failed to load dashboard stats: $e');
    }
  }

  /// Loads admin dashboard statistics.
  Future<void> loadAdminDashboardStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _adminDashboardStats =
          await DatabaseService.instance.getAdminDashboardStats();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load dashboard statistics: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Retrieves a single survey by ID.
  Future<SurveyModel?> getSurveyById(String surveyId) async {
    try {
      return await DatabaseService.instance.getSurveyById(surveyId);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to get survey: $e');
      return null;
    }
  }

  /// Saves a survey as a draft.
  Future<bool> saveDraft(SurveyModel survey) async {
    try {
      await DatabaseService.instance.insertSurvey(survey);
      // Update farmer index for duplicate detection
      await DatabaseService.instance.upsertFarmerIndex(
        survey.surveyId,
        survey.farmerName,
        survey.mobileNumber,
        survey.aadhaarNumber,
        survey.village,
        survey.createdBy,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to save draft: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
      return false;
    }
  }

  /// Updates an existing survey.
  Future<bool> updateSurvey(SurveyModel survey) async {
    try {
      await DatabaseService.instance.updateSurvey(survey);
      // Update farmer index
      await DatabaseService.instance.upsertFarmerIndex(
        survey.surveyId,
        survey.farmerName,
        survey.mobileNumber,
        survey.aadhaarNumber,
        survey.village,
        survey.createdBy,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update survey: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
      return false;
    }
  }

  /// Submits a draft survey for synchronization.
  Future<bool> submitSurvey(String surveyId) async {
    try {
      await DatabaseService.instance.markSurveyAsSubmitted(
        surveyId,
        DateTime.now(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to submit survey: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
      return false;
    }
  }

  /// Soft-deletes a survey (marks as deleted, does not remove from DB).
  Future<bool> softDeleteSurvey(String surveyId) async {
    try {
      await DatabaseService.instance.markSurveyAsDeleted(surveyId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete survey: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
      return false;
    }
  }

  /// Checks for duplicate farmers based on mobile number.
  Future<List<Map<String, dynamic>>> checkDuplicates(
    String mobileNumber, {
    String? aadhaarNumber,
    String? farmerName,
    String? village,
    String? excludeSurveyId,
  }) async {
    try {
      return await DatabaseService.instance.findDuplicateFarmers(
        mobileNumber,
        aadhaarNumber: aadhaarNumber,
        farmerName: farmerName,
        village: village,
        excludeSurveyId: excludeSurveyId,
      );
    } catch (e) {
      AppLogger.error(_tag, 'Duplicate check failed: $e');
      return [];
    }
  }

  /// Gets survey count grouped by village.
  Future<List<Map<String, dynamic>>> getSurveysByVillage() async {
    try {
      return await DatabaseService.instance.getSurveysByVillage();
    } catch (e) {
      AppLogger.error(_tag, 'Failed to get village stats: $e');
      return [];
    }
  }

  /// Gets survey count grouped by staff member.
  Future<List<Map<String, dynamic>>> getSurveysByStaff() async {
    try {
      return await DatabaseService.instance.getSurveysByStaff();
    } catch (e) {
      AppLogger.error(_tag, 'Failed to get staff stats: $e');
      return [];
    }
  }

  /// Clears the current error.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Internal: loads all surveys for admin (no per-user restriction).
  Future<List<SurveyModel>> _loadAdminSurveys({
    String? status,
    String? syncStatus,
    String? village,
    String? searchQuery,
    int limit = 100,
    int offset = 0,
  }) async {
    return await DatabaseService.instance.getAllSurveys(
      status: status,
      syncStatus: syncStatus,
      village: village,
      searchQuery: searchQuery,
      limit: limit,
      offset: offset,
    );
  }

  /// Loads soft-deleted surveys (recycle bin) into [_surveys].
  Future<void> loadDeletedSurveys() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _surveys =
          await DatabaseService.instance.getDeletedSurveys();
    } catch (e) {
      _error = 'Failed to load deleted surveys: $e';
      AppLogger.error(_tag, _error!);
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Restores a soft-deleted survey (local + server).
  Future<bool> restoreSurvey(String surveyId, String restoredBy) async {
    try {
      await DatabaseService.instance.restoreSurvey(surveyId, restoredBy);
      final ok = await SyncService.instance.restoreSurveyRemotely(
        surveyId,
        restoredBy: restoredBy,
      );
      if (!ok) {
        _error = 'Restored locally; server update failed (will retry on sync).';
        AppLogger.warning(_tag, _error!);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to restore survey: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
      return false;
    }
  }

  /// Permanently deletes a survey locally and on the server (photo included).
  Future<bool> permanentlyDeleteSurvey(
    String surveyId, {
    String? photoStoragePath,
  }) async {
    try {
      final ok = await SyncService.instance.permanentlyDeleteSurveyRemotely(
        surveyId,
        photoStoragePath: photoStoragePath,
      );
      if (!ok) {
        _error = 'Server deletion failed; removing local copy only.';
        AppLogger.warning(_tag, _error!);
      }
      await DatabaseService.instance.permanentlyDeleteSurvey(surveyId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to permanently delete survey: $e';
      AppLogger.error(_tag, _error!);
      notifyListeners();
      return false;
    }
  }
}
