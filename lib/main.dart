import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'app.dart';
import 'app/app_config.dart';
import 'app/configs/peers_global_config.dart';
import 'core/cache/app_cache_keys.dart';
import 'core/di/app_dependencies.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('[Firebase] Initialization note/warning: $e');
  }

  // Default to Peers Global configuration
  if (!AppConfig.isInitialized) {
    AppConfig.set(peersGlobalConfig);
  }

  final dependencies = await AppDependencies.initialize();
  await LiquidGlassWidgets.initialize();

  // Print Bearer token on every restart
  try {
    final token = await dependencies.cacheStore.get<String>(
      AppCacheBoxes.authBox,
      AppCacheKeys.authToken,
    );
    if (token != null && token.isNotEmpty) {
      debugPrint('\n====================================================');
      debugPrint('🔑 [AUTH] BEARER TOKEN ON STARTUP:');
      debugPrint('Bearer $token');
      debugPrint('====================================================\n');
    } else {
      debugPrint(
        '\n🔑 [AUTH] BEARER TOKEN: (No active session / not logged in)\n',
      );
    }
  } catch (_) {}

  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MyApp(dependencies: dependencies, config: AppConfig.current),
    ),
  );
}
