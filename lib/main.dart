import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/services/connectivity_service.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ConnectivityService.instance.initialize();

  runApp(const PhiaApp());
}