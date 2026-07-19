import 'package:flutter/foundation.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// State management for authentication and user profile.
///
/// Wraps [AuthService] and exposes reactive state for the current user,
/// loading status, and error messages.
class AuthProvider extends ChangeNotifier {
  static const _tag = 'AuthProvider';

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  /// The currently authenticated user's profile.
  UserModel? get currentUser => _currentUser;

  /// Whether an auth operation is in progress.
  bool get isLoading => _isLoading;

  /// The last error message, if any.
  String? get error => _error;

  /// Whether a user is currently signed in.
  bool get isLoggedIn => _currentUser != null;

  /// Whether the current user has admin privileges.
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  /// Whether the current user is a staff member.
  bool get isStaff => _currentUser?.isStaff ?? false;

  /// The current user's UID, if signed in.
  String? get currentUserId => _currentUser?.uid;

  /// The current user's display name.
  String get displayName => _currentUser?.displayName ?? '';

  /// Signs in with email and password.
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await AuthService.instance.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      AppLogger.info(_tag, 'Sign-in successful: ${_currentUser!.displayName}');
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      AppLogger.error(_tag, 'Sign-in failed: $e');
      return false;
    }
  }

  /// Signs out the current user and resets all state.
  Future<void> signOut() async {
    try {
      await AuthService.instance.signOut();
    } catch (e) {
      AppLogger.error(_tag, 'Sign-out error: $e');
    }
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  /// Loads the current user's profile from Firestore or local cache.
  ///
  /// This is called on app startup to restore the authenticated session.
  Future<void> loadCurrentUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await AuthService.instance.getCurrentUserProfile();
      if (_currentUser == null) {
        // No cached profile — user needs to sign in again
        AppLogger.info(_tag, 'No user profile found');
      }
    } catch (e) {
      AppLogger.error(_tag, 'Failed to load user profile: $e');
      // Try cached profile as last resort
      _currentUser = await AuthService.instance.getCachedUserProfile();
      // If cache also fails but Firebase Auth still has a session (e.g. first
      // launch after install where no sync has run yet), build a minimal
      // profile from the Firebase user so the user reaches a dashboard
      // instead of getting sent to the login screen.
      if (_currentUser == null) {
        final firebaseUser = AuthService.instance.currentUser;
        if (firebaseUser != null) {
          final now = DateTime.now();
          _currentUser = UserModel(
            uid: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            displayName: firebaseUser.displayName ?? firebaseUser.email ?? 'User',
            role: 'staff',
            isActive: true,
            createdAt: now,
            updatedAt: now,
          );
          AppLogger.info(_tag, 'Created minimal profile from Firebase user as fallback');
        }
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Checks if the current user's account is still active (online check).
  Future<bool> checkAccountStatus() async {
    if (!isLoggedIn) return false;
    final isActive = await AuthService.instance.checkAccountStatus();
    if (!isActive) {
      _currentUser = null;
      _error = 'Your account has been deactivated.';
      notifyListeners();
    }
    return isActive;
  }

  /// Clears the current error message.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
