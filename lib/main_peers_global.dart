import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'app/app_config.dart';
import 'app/configs/peers_global_config.dart';
import 'core/di/app_dependencies.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('[Firebase] Init note: $e');
  }

  // Initialize AppConfig for Peers Global Unity
  AppConfig.set(peersGlobalConfig);

  final dependencies = await AppDependencies.initialize();

  runApp(
    MyApp(
      dependencies: dependencies,
      config: peersGlobalConfig,
    ),
  );
}
