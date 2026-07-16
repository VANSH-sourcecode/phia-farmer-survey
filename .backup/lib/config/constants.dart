/// Application-wide constant values.
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'PHIA Foundation';
  static const String appVersion = '1.0.0';

  // Default location values
  static const String defaultDistrict = 'Pathankot';
  static const String defaultState = 'Punjab';

  // Form dropdown options
  static const List<String> genderOptions = ['Male', 'Female', 'Other'];
  static const List<String> landUnitOptions = ['Acres', 'Hectares', 'Kanal', 'Bigha'];
  static const List<String> blockOptions = [
    'Pathankot',
    'Dhar Kalan',
    'Narot Jaimal Singh',
  ];

  // Sync settings
  static const int syncRetryMaxAttempts = 5;
  static const int periodicSyncIntervalMinutes = 5;

  // Photo settings
  static const int photoMaxDimension = 1280;
  static const int photoQuality = 80;
  static const int photoRetentionDays = 30;

  // Data retention
  static const int recycleBinRetentionDays = 90;

  // Notification settings
  static const int pendingSyncReminderHours = 24;

  // Pagination
  static const int surveysPerPage = 20;

  // GPS
  static const double minGpsAccuracyMeters = 50.0;
}
