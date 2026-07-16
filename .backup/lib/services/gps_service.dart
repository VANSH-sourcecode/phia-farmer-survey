import 'package:geolocator/geolocator.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Service for capturing GPS coordinates using the device's location hardware.
///
/// GPS works independently of internet connectivity, making it fully
/// functional offline. This service handles permission requests,
/// location capture, and accuracy validation.
class GpsService {
  static const _tag = 'GpsService';

  /// Checks current location permission status and requests if needed.
  ///
  /// Returns `true` if permission is granted (either 'always' or 'whileInUse').
  Future<bool> checkAndRequestPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        AppLogger.info(_tag, 'Location permission denied, requesting...');
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          AppLogger.warning(_tag, 'Location permission denied by user');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        AppLogger.warning(_tag, 'Location permission permanently denied');
        return false;
      }

      AppLogger.info(_tag, 'Location permission granted: $permission');
      return true;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Permission check failed', e, stack);
      return false;
    }
  }

  /// Captures the current GPS location.
  ///
  /// Returns a map containing:
  /// - `latitude`: The latitude coordinate
  /// - `longitude`: The longitude coordinate
  /// - `accuracy`: The accuracy of the reading in meters
  /// - `isAccurate`: Whether the accuracy meets the minimum threshold
  ///
  /// Throws descriptive error messages if location services are
  /// disabled, permission is denied, or capture times out.
  Future<Map<String, dynamic>> captureLocation() async {
    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled. Please enable GPS in your device settings.';
      }

      // Check and request permission
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        throw 'Location permission is required to capture GPS coordinates. Please grant location access in your device settings.';
      }

      AppLogger.info(_tag, 'Capturing location...');

      // Get current position with high accuracy
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );

      final isAccurate = position.accuracy <= AppConstants.minGpsAccuracyMeters;

      if (!isAccurate) {
        AppLogger.warning(
          _tag,
          'Location captured with low accuracy: ${position.accuracy.toStringAsFixed(1)}m '
          '(threshold: ${AppConstants.minGpsAccuracyMeters}m)',
        );
      }

      AppLogger.info(
        _tag,
        'Location captured: ${position.latitude}, ${position.longitude} '
        '(accuracy: ${position.accuracy.toStringAsFixed(1)}m)',
      );

      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'isAccurate': isAccurate,
      };
    } on LocationServiceDisabledException {
      throw 'Location services are disabled. Please enable GPS in your device settings.';
    } catch (e) {
      if (e is String) rethrow;

      if (e.toString().contains('TimeoutException') ||
          e.toString().contains('timed out')) {
        throw 'GPS signal is weak. Please move to an open area and try again.';
      }

      AppLogger.error(_tag, 'Location capture failed', e);
      throw 'Failed to capture location. Please ensure GPS is enabled and try again.';
    }
  }

  /// Checks if location services are enabled on the device.
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      AppLogger.error(_tag, 'Location service check failed', e);
      return false;
    }
  }
}
