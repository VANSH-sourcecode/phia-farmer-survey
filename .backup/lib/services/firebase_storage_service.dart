import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Service for uploading and managing files in Firebase Storage.
///
/// Handles survey photo uploads with proper error handling and
/// provides download URLs for synced photos.
class FirebaseStorageService {
  FirebaseStorageService._();
  static final FirebaseStorageService instance = FirebaseStorageService._();

  static const _tag = 'FirebaseStorageService';

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a survey photo to Firebase Storage.
  ///
  /// Uploads the file at [localPath] to `surveys/{surveyId}/farmer_photo.jpg`.
  ///
  /// Returns a map with:
  /// - `url`: The download URL of the uploaded file
  /// - `storagePath`: The Storage path for future reference/deletion
  ///
  /// Throws on upload failure.
  Future<Map<String, String>> uploadSurveyPhoto(
    String surveyId,
    String localPath,
  ) async {
    try {
      final file = File(localPath);
      if (!await file.exists()) {
        throw 'Photo file not found at: $localPath';
      }

      final storagePath = 'surveys/$surveyId/farmer_photo.jpg';
      final ref = _storage.ref(storagePath);

      AppLogger.info(_tag, 'Uploading photo for survey: $surveyId');

      // Upload with metadata
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'surveyId': surveyId,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      await ref.putFile(file, metadata);

      // Get download URL
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info(_tag, 'Photo uploaded successfully for survey: $surveyId');

      return {
        'url': downloadUrl,
        'storagePath': storagePath,
      };
    } on FirebaseException catch (e) {
      AppLogger.error(_tag, 'Firebase Storage error: ${e.code}', e);
      throw 'Photo upload failed: ${_mapStorageError(e.code)}';
    } catch (e, stack) {
      if (e is String) rethrow;
      AppLogger.error(_tag, 'Photo upload failed', e, stack);
      throw 'Photo upload failed. Please try again.';
    }
  }

  /// Deletes a photo from Firebase Storage.
  ///
  /// Used when an admin permanently deletes a survey.
  Future<void> deletePhoto(String storagePath) async {
    try {
      await _storage.ref(storagePath).delete();
      AppLogger.info(_tag, 'Photo deleted: $storagePath');
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        AppLogger.warning(_tag, 'Photo already deleted or not found: $storagePath');
        return;
      }
      AppLogger.error(_tag, 'Photo deletion failed: ${e.code}', e);
      throw 'Failed to delete photo from server.';
    } catch (e, stack) {
      AppLogger.error(_tag, 'Photo deletion failed', e, stack);
    }
  }

  /// Maps Firebase Storage error codes to user-friendly messages.
  String _mapStorageError(String code) {
    switch (code) {
      case 'storage/unauthorized':
        return 'You do not have permission to upload photos.';
      case 'storage/canceled':
        return 'Upload was cancelled.';
      case 'storage/retry-limit-exceeded':
        return 'Upload timed out. Please check your connection.';
      case 'storage/quota-exceeded':
        return 'Storage quota exceeded. Contact administrator.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
