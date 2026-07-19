/// A validated GPS coordinate reading.
///
/// Returned by [GpsService.captureLocation]. All values are captured
/// from the device's location hardware at a single point in time.
class GpsLocation {
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final bool isAccurate;

  const GpsLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.isAccurate,
  });
}
