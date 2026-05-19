import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:logging/logging.dart';
import 'package:sayyr/app/app.dart';
import 'package:sayyr/services/auth_service.dart';
import 'package:sayyr/services/config_service.dart';
import 'package:sayyr/widgets/restart_widget.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize ConfigService for secure API key management via Firebase Functions
  try {
    await ConfigService.instance.initialize();
    debugPrint('ConfigService initialized successfully');
  } catch (e) {
    debugPrint('Failed to initialize ConfigService: $e');
    debugPrint('Falling back to hardcoded API keys');
  }

  // Initialize AuthService to set persistence
  final authService = AuthService();
  await authService.initAuth();
  
  // Initialize logger
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');
  });
  
  runApp(
    const RestartWidget(
      child: MyApp(),
    ),
  );
}
