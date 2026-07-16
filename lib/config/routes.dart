/// Named route constants for all application screens.
class AppRoutes {
  AppRoutes._();

  // Common routes
  static const String splash = '/';
  static const String login = '/login';

  // Staff routes
  static const String staffDashboard = '/staff/dashboard';
  static const String newSurvey = '/staff/survey/new';
  static const String editDraft = '/staff/survey/edit';
  static const String mySurveys = '/staff/surveys';
  static const String draftSurveys = '/staff/drafts';
  static const String pendingSync = '/staff/pending-sync';
  static const String surveyDetail = '/staff/survey/detail';
  static const String staffProfile = '/staff/profile';

  // Admin routes
  static const String adminDashboard = '/admin/dashboard';
  static const String allSurveys = '/admin/surveys';
  static const String adminSurveyDetail = '/admin/survey/detail';
  static const String staffManagement = '/admin/staff';
  static const String addStaff = '/admin/staff/add';
  static const String editStaff = '/admin/staff/edit';
  static const String mapView = '/admin/map';
  static const String exportData = '/admin/export';
  static const String mapViewScreen = '/admin/map-view';
  static const String recycleBin = '/admin/recycle-bin';
  static const String auditLog = '/admin/audit-log';
  static const String adminProfile = '/admin/profile';
}
