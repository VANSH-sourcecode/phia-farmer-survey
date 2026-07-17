import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Authentication service handling Firebase Auth operations.
///
/// Manages user sign-in/sign-out, staff account creation (using secondary
/// FirebaseApp to avoid signing out admin), profile management, and
/// password operations.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _tag = 'AuthService';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Returns the currently signed-in Firebase user, if any.
  User? get currentUser => _auth.currentUser;

  /// Returns the UID of the currently signed-in user, if any.
  String? get currentUserId => _auth.currentUser?.uid;

  /// Whether a user is currently signed in.
  bool get isLoggedIn => _auth.currentUser != null;

  /// Signs in a user with email and password.
  ///
  /// After Firebase Auth sign-in, fetches the user profile from Firestore,
  /// checks if the account is active, updates last login time, and caches
  /// the profile locally in SQLite for offline access.
  ///
  /// Throws [String] with user-friendly error messages on failure.
  Future<UserModel> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;
      AppLogger.info(_tag, 'Firebase Auth sign-in successful for: $email');

      // Fetch user profile from Firestore
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        await _auth.signOut();
        throw 'Account not found. Please contact your administrator.';
      }

      final user = UserModel.fromFirestore(doc.data()!, doc.id);

      // Check if account is active
      if (!user.isActive) {
        await _auth.signOut();
        throw 'Your account has been deactivated. Please contact your administrator.';
      }

      // Update last login timestamp in Firestore
      await _firestore.collection('users').doc(uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });

      // Cache profile locally for offline access
      final updatedUser = user.copyWith(lastLoginAt: DateTime.now());
      await DatabaseService.instance.cacheUserProfile(updatedUser);

      AppLogger.info(_tag, 'Sign-in complete for ${user.displayName} (${user.role})');
      return updatedUser;
    } on FirebaseAuthException catch (e) {
      AppLogger.error(_tag, 'Firebase Auth error: ${e.code}', e);
      throw _mapAuthError(e.code);
    } on String {
      rethrow;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Sign-in failed', e, stack);
      throw 'Sign-in failed. Please check your internet connection and try again.';
    }
  }

  /// Signs out the current user and clears local profile cache.
  Future<void> signOut() async {
    try {
      await DatabaseService.instance.clearUserProfile();
      await _auth.signOut();
      AppLogger.info(_tag, 'User signed out successfully');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Sign-out error', e, stack);
      // Force sign out even if cache clearing fails
      await _auth.signOut();
    }
  }

  /// Fetches the current user's profile.
  ///
  /// Tries Firestore first (if online), falls back to SQLite cache (if offline).
  Future<UserModel?> getCurrentUserProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;

    try {
      // Try Firestore first
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final user = UserModel.fromFirestore(doc.data()!, doc.id);
        // Update local cache
        await DatabaseService.instance.cacheUserProfile(user);
        return user;
      }
    } catch (e) {
      AppLogger.warning(_tag, 'Firestore fetch failed, using cached profile: $e');
    }

    // Fall back to cached profile
    return getCachedUserProfile();
  }

  /// Retrieves the locally cached user profile from SQLite.
  Future<UserModel?> getCachedUserProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;
    return DatabaseService.instance.getCachedUserProfile(uid);
  }

  /// Creates a new staff account.
  ///
  /// Uses a secondary FirebaseApp instance to create the account without
  /// signing out the currently authenticated admin. This is the standard
  /// pattern for Flutter client-side admin account creation.
  ///
  /// Flow:
  /// 1. Create secondary FirebaseApp
  /// 2. Create user with secondary FirebaseAuth
  /// 3. Create Firestore user document
  /// 4. Sign out and delete secondary app
  /// 5. Admin remains signed in on primary app
  Future<String> createStaffAccount({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required String creatorUid,
    required String creatorName,
  }) async {
    FirebaseApp? secondaryApp;
    try {
      // Create a secondary FirebaseApp to avoid signing out the admin
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp_${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      // Create the user account
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final newUid = credential.user!.uid;
      AppLogger.info(_tag, 'Created Firebase Auth account for: $email (uid: $newUid)');

      // Create the Firestore user document
      final now = DateTime.now();
      final newUser = UserModel(
        uid: newUid,
        email: email.trim(),
        displayName: displayName.trim(),
        phoneNumber: phoneNumber.trim(),
        role: 'staff',
        isActive: true,
        pendingSyncCount: 0,
        totalSurveys: 0,
        createdAt: now,
        updatedAt: now,
        createdBy: creatorUid,
      );

      await _firestore.collection('users').doc(newUid).set(newUser.toFirestore());
      AppLogger.info(_tag, 'Created Firestore profile for: $displayName');

      // Clean up secondary app
      await secondaryAuth.signOut();
      await secondaryApp.delete();

      return newUid;
    } on FirebaseAuthException catch (e) {
      AppLogger.error(_tag, 'Staff account creation auth error: ${e.code}', e);
      throw _mapAuthError(e.code);
    } catch (e, stack) {
      AppLogger.error(_tag, 'Staff account creation failed', e, stack);
      throw 'Failed to create staff account. Please try again.';
    } finally {
      // Ensure secondary app is cleaned up even on error
      if (secondaryApp != null) {
        try {
          await secondaryApp.delete();
        } catch (_) {}
      }
    }
  }

  /// Updates a staff member's profile in Firestore.
  Future<void> updateStaffProfile(
    String uid, {
    String? displayName,
    String? phoneNumber,
    bool? isActive,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (displayName != null) updates['displayName'] = displayName.trim();
      if (phoneNumber != null) updates['phoneNumber'] = phoneNumber.trim();
      if (isActive != null) updates['isActive'] = isActive;

      await _firestore.collection('users').doc(uid).update(updates);
      AppLogger.info(_tag, 'Updated staff profile: $uid');
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to update staff profile', e, stack);
      throw 'Failed to update staff profile. Please try again.';
    }
  }

  /// Sends a password reset email to the specified address.
  Future<void> resetStaffPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      AppLogger.info(_tag, 'Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      AppLogger.error(_tag, 'Password reset error: ${e.code}', e);
      throw _mapAuthError(e.code);
    } catch (e, stack) {
      AppLogger.error(_tag, 'Password reset failed', e, stack);
      throw 'Failed to send password reset email.';
    }
  }

  /// Changes the current user's password.
  ///
  /// Requires re-authentication with the current password first.
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'Not signed in.';

      // Re-authenticate
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);
      AppLogger.info(_tag, 'Password changed successfully');
    } on FirebaseAuthException catch (e) {
      AppLogger.error(_tag, 'Password change error: ${e.code}', e);
      if (e.code == 'wrong-password') {
        throw 'Current password is incorrect.';
      }
      throw _mapAuthError(e.code);
    } catch (e, stack) {
      if (e is String) rethrow;
      AppLogger.error(_tag, 'Password change failed', e, stack);
      throw 'Failed to change password. Please try again.';
    }
  }

  /// Retrieves all staff members from Firestore.
  ///
  /// Note: no server-side orderBy is used. The query filters by role only
  /// (a single-field, automatically-indexed filter), so it needs NO composite
  /// index and works even before firestore.indexes.json is deployed. Sorting
  /// is done client-side in StaffManagementScreen._filterStaff.
  Future<List<UserModel>> getAllStaff() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'staff')
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to fetch staff list', e, stack);
      rethrow;
    }
  }

  /// Retrieves a single staff member's profile.
  Future<UserModel?> getStaffById(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc.data()!, doc.id);
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to fetch staff profile: $uid', e, stack);
      return null;
    }
  }

  /// Checks if the current user's account is still active.
  ///
  /// Should be called when the app comes online to verify the account
  /// hasn't been deactivated since the last online check.
  Future<bool> checkAccountStatus() async {
    final uid = currentUserId;
    if (uid == null) return false;

    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return false;

      final isActive = doc.data()?['isActive'] as bool? ?? false;
      if (!isActive) {
        AppLogger.warning(_tag, 'Account has been deactivated: $uid');
        await signOut();
        return false;
      }
      return true;
    } catch (e) {
      // If we can't check (offline), assume still active
      AppLogger.warning(_tag, 'Could not verify account status (likely offline)');
      return true;
    }
  }

  /// Maps Firebase Auth error codes to user-friendly messages.
  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact your administrator.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
