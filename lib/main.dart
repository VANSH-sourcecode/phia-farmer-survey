import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:phia_farmer_survey/app.dart';
import 'package:phia_farmer_survey/firebase_options.dart';
import 'package:phia_farmer_survey/services/connectivity_service.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Application entry point.
///
/// Initializes Firebase, connectivity monitoring, and system UI
/// before launching the [PhiaApp] widget tree.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for field use
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.info('Main', 'Firebase initialized successfully');
  } catch (e, stack) {
    AppLogger.error('Main', 'Firebase initialization failed', e, stack);
  }

  try {
    // Initialize connectivity monitoring
    await ConnectivityService.instance.initialize();
    AppLogger.info('Main', 'Connectivity service initialized');
  } catch (e) {
    AppLogger.error('Main', 'Connectivity service init failed', e);
  }

  runApp(const PhiaApp());
}
