import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Service for capturing, compressing, and managing farmer photographs.
///
/// Photos are captured via camera or gallery, compressed to reduce
/// storage and upload size, and saved to the app's private directory.
/// Photos persist across app restarts and are cleaned up automatically
/// after successful synchronization and a retention period.
class PhotoService {
  static const _tag = 'PhotoService';
  static const _photosDir = 'photos';

  final ImagePicker _picker = ImagePicker();

  /// Captures a photo from the device camera.
  ///
  /// The photo is automatically compressed and saved to the app's
  /// private directory with the naming convention: `{surveyId}_farmer.jpg`.
  ///
  /// Returns the file path of the saved photo, or `null` if the user
  /// cancelled the camera.
  Future<String?> captureFromCamera(String surveyId) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: AppConstants.photoMaxDimension.toDouble(),
        maxHeight: AppConstants.photoMaxDimension.toDouble(),
        imageQuality: AppConstants.photoQuality,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (pickedFile == null) {
        AppLogger.info(_tag, 'Camera capture cancelled by user');
        return null;
      }

      final savedPath = await _saveAndCompress(pickedFile.path, surveyId);
      AppLogger.info(_tag, 'Camera photo saved: $savedPath');
      return savedPath;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Camera capture failed', e, stack);
      throw 'Failed to capture photo. Please try again.';
    }
  }

  /// Picks a photo from the device gallery.
  ///
  /// The photo is automatically compressed and saved to the app's
  /// private directory.
  ///
  /// Returns the file path, or `null` if the user cancelled.
  Future<String?> pickFromGallery(String surveyId) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: AppConstants.photoMaxDimension.toDouble(),
        maxHeight: AppConstants.photoMaxDimension.toDouble(),
        imageQuality: AppConstants.photoQuality,
      );

      if (pickedFile == null) {
        AppLogger.info(_tag, 'Gallery pick cancelled by user');
        return null;
      }

      final savedPath = await _saveAndCompress(pickedFile.path, surveyId);
      AppLogger.info(_tag, 'Gallery photo saved: $savedPath');
      return savedPath;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Gallery pick failed', e, stack);
      throw 'Failed to select photo. Please try again.';
    }
  }

  /// Compresses and saves the photo to the app's private directory.
  ///
  /// Resizes the image so that the longest side is at most
  /// [AppConstants.photoMaxDimension] pixels, maintaining aspect ratio.
  /// Encodes as JPEG with quality [AppConstants.photoQuality].
  Future<String> _saveAndCompress(String sourcePath, String surveyId) async {
    try {
      final bytes = await File(sourcePath).readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw 'Could not decode image file.';
      }

      // Resize if needed, maintaining aspect ratio
      img.Image resized;
      const maxDim = AppConstants.photoMaxDimension;

      if (image.width > maxDim || image.height > maxDim) {
        if (image.width >= image.height) {
          resized = img.copyResize(image, width: maxDim);
        } else {
          resized = img.copyResize(image, height: maxDim);
        }
        AppLogger.debug(
          _tag,
          'Resized from ${image.width}x${image.height} to ${resized.width}x${resized.height}',
        );
      } else {
        resized = image;
      }

      // Encode as JPEG
      final compressed = img.encodeJpg(resized, quality: AppConstants.photoQuality);

      // Save to app directory
      final savePath = await _getSavePath(surveyId);
      final saveDir = Directory(path.dirname(savePath));
      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }

      await File(savePath).writeAsBytes(compressed);

      final originalSize = bytes.length;
      final compressedSize = compressed.length;
      AppLogger.info(
        _tag,
        'Photo compressed: ${_formatBytes(originalSize)} → ${_formatBytes(compressedSize)} '
        '(${(compressedSize / originalSize * 100).toStringAsFixed(0)}%)',
      );

      return savePath;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Photo compression failed', e, stack);
      // Fall back to saving uncompressed
      final savePath = await _getSavePath(surveyId);
      final saveDir = Directory(path.dirname(savePath));
      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }
      await File(sourcePath).copy(savePath);
      return savePath;
    }
  }

  /// Generates the save path for a survey's photo.
  Future<String> _getSavePath(String surveyId) async {
    final appDir = await getApplicationDocumentsDirectory();
    return path.join(appDir.path, _photosDir, '${surveyId}_farmer.jpg');
  }

  /// Deletes a local photo file if it exists.
  Future<void> deleteLocalPhoto(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) return;

    try {
      final file = File(photoPath);
      if (await file.exists()) {
        await file.delete();
        AppLogger.info(_tag, 'Deleted local photo: $photoPath');
      }
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to delete photo: $photoPath', e, stack);
    }
  }

  /// Deletes multiple local photo files.
  ///
  /// Used for batch cleanup of old synced photos.
  Future<void> cleanupOldPhotos(List<String> photoPaths) async {
    int deleted = 0;
    for (final photoPath in photoPaths) {
      try {
        final file = File(photoPath);
        if (await file.exists()) {
          await file.delete();
          deleted++;
        }
      } catch (e) {
        AppLogger.warning(_tag, 'Failed to cleanup photo: $photoPath');
      }
    }
    AppLogger.info(_tag, 'Cleaned up $deleted/${photoPaths.length} old photos');
  }

  /// Calculates the total size of all locally stored photos.
  Future<int> getLocalPhotosSize() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final photosDir = Directory(path.join(appDir.path, _photosDir));

      if (!await photosDir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in photosDir.list()) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }
      return totalSize;
    } catch (e) {
      AppLogger.error(_tag, 'Failed to calculate photos size', e);
      return 0;
    }
  }

  /// Checks if a local photo file exists.
  Future<bool> photoExists(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) return false;
    return File(photoPath).exists();
  }

  /// Formats bytes to human-readable string.
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
