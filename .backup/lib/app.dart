import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/theme/app_theme.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/providers/theme_provider.dart';
import 'package:phia_farmer_survey/screens/splash_screen.dart';
import 'package:phia_farmer_survey/screens/login_screen.dart';
import 'package:phia_farmer_survey/screens/staff/staff_dashboard.dart';
import 'package:phia_farmer_survey/screens/staff/new_survey_screen.dart';
import 'package:phia_farmer_survey/screens/staff/my_surveys_screen.dart';
import 'package:phia_farmer_survey/screens/staff/draft_surveys_screen.dart';
import 'package:phia_farmer_survey/screens/staff/pending_sync_screen.dart';
import 'package:phia_farmer_survey/screens/staff/survey_detail_screen.dart';
import 'package:phia_farmer_survey/screens/staff/staff_profile_screen.dart';
import 'package:phia_farmer_survey/screens/admin/admin_dashboard.dart';
import 'package:phia_farmer_survey/screens/admin/all_surveys_screen.dart';
import 'package:phia_farmer_survey/screens/admin/admin_survey_detail_screen.dart';
import 'package:phia_farmer_survey/screens/admin/staff_management_screen.dart';
import 'package:phia_farmer_survey/screens/admin/add_staff_screen.dart';
import 'package:phia_farmer_survey/screens/admin/edit_staff_screen.dart';
import 'package:phia_farmer_survey/screens/admin/export_screen.dart';
import 'package:phia_farmer_survey/screens/admin/map_view_screen.dart';
import 'package:phia_farmer_survey/screens/admin/recycle_bin_screen.dart';
import 'package:phia_farmer_survey/screens/admin/audit_log_screen.dart';
import 'package:phia_farmer_survey/screens/admin/admin_profile_screen.dart';

/// The root widget of the PHIA Farmer Survey application.
///
/// Sets up the provider tree, theme configuration, and routing.
class PhiaApp extends StatelessWidget {
  const PhiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SurveyProvider()),
        ChangeNotifierProvider(create: (_) => SyncProvider()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'PHIA Foundation',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: _generateRoute,
          );
        },
      ),
    );
  }

  /// Generates routes dynamically, passing arguments where needed.
  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buildRoute(const SplashScreen(), settings);

      case AppRoutes.login:
        return _buildRoute(const LoginScreen(), settings);

      // ── Staff Routes ──────────────────────────────────────────────────
      case AppRoutes.staffDashboard:
        return _buildRoute(const StaffDashboard(), settings);

      case AppRoutes.newSurvey:
        return _buildRoute(const NewSurveyScreen(), settings);

      case AppRoutes.editDraft:
        final surveyId = settings.arguments as String?;
        return _buildRoute(NewSurveyScreen(surveyId: surveyId), settings);

      case AppRoutes.mySurveys:
        return _buildRoute(const MySurveysScreen(), settings);

      case AppRoutes.draftSurveys:
        return _buildRoute(const DraftSurveysScreen(), settings);

      case AppRoutes.pendingSync:
        return _buildRoute(const PendingSyncScreen(), settings);

      case AppRoutes.surveyDetail:
        final surveyId = settings.arguments as String;
        return _buildRoute(SurveyDetailScreen(surveyId: surveyId), settings);

      case AppRoutes.staffProfile:
        return _buildRoute(const StaffProfileScreen(), settings);

      // ── Admin Routes ──────────────────────────────────────────────────
      case AppRoutes.adminDashboard:
        return _buildRoute(const AdminDashboard(), settings);

      case AppRoutes.allSurveys:
        return _buildRoute(const AllSurveysScreen(), settings);

      case AppRoutes.adminSurveyDetail:
        final surveyId = settings.arguments as String;
        return _buildRoute(
            AdminSurveyDetailScreen(surveyId: surveyId), settings);

      case AppRoutes.staffManagement:
        return _buildRoute(const StaffManagementScreen(), settings);

      case AppRoutes.addStaff:
        return _buildRoute(const AddStaffScreen(), settings);

      case AppRoutes.editStaff:
        final staffUid = settings.arguments as String;
        return _buildRoute(EditStaffScreen(staffUid: staffUid), settings);

      case AppRoutes.exportData:
        return _buildRoute(const ExportScreen(), settings);

      case AppRoutes.mapViewScreen:
        return _buildRoute(const MapViewScreen(), settings);

      case AppRoutes.recycleBin:
        return _buildRoute(const RecycleBinScreen(), settings);

      case AppRoutes.auditLog:
        return _buildRoute(const AuditLogScreen(), settings);

      case AppRoutes.adminProfile:
        return _buildRoute(const AdminProfileScreen(), settings);

      default:
        return _buildRoute(const SplashScreen(), settings);
    }
  }

  /// Helper to build a MaterialPageRoute.
  MaterialPageRoute _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings,
    );
  }
}
