import 'package:flutter/material.dart';
import 'app/app_config.dart';
import 'core/di/app_dependencies.dart';
import 'core/di/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/services/deep_link_service.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_screenshot_manager.dart';
import 'core/widgets/connectivity_overlay.dart';
import 'core/widgets/shorebird_update_overlay.dart';
import 'features/maintenance/data/models/maintenance_model.dart';
import 'features/maintenance/presentation/screens/maintenance_screen.dart';
import 'features/maintenance/services/maintenance_service.dart';

class MyApp extends StatelessWidget {
  final AppDependencies dependencies;
  final AppConfig? config;

  const MyApp({super.key, required this.dependencies, this.config});

  @override
  Widget build(BuildContext context) {
    final activeConfig =
        config ?? (AppConfig.isInitialized ? AppConfig.current : null);
    final appTitle = activeConfig?.appName ?? 'Peers Global Unity';
    final appTheme = activeConfig?.activeTheme ?? AppTheme.lightTheme;
    final appDarkTheme = activeConfig?.activeDarkTheme ?? AppTheme.darkTheme;

    return AppProviders(
      dependencies: dependencies,
      child: MaterialApp(
        title: appTitle,
        navigatorKey: DeepLinkService.instance.navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        darkTheme: appDarkTheme,
        themeMode: ThemeMode.light,
        initialRoute: AppRoutes.splash,
        onGenerateInitialRoutes: (String initialRoute) {
          final lower = initialRoute.toLowerCase();
          if (lower.startsWith('http://') ||
              lower.startsWith('https://') ||
              lower.startsWith('peersunity://')) {
            final parsedUri = Uri.tryParse(initialRoute);
            if (parsedUri != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                DeepLinkService.instance.didPushRouteInformation(
                  RouteInformation(uri: parsedUri),
                );
              });
            }
          }
          return [
            AppRouter.onGenerateRoute(
              const RouteSettings(name: AppRoutes.splash),
            ),
          ];
        },
        onGenerateRoute: AppRouter.onGenerateRoute,
        navigatorObservers: [AppRouter.routeObserver],
        builder: (context, child) => RepaintBoundary(
          key: AppScreenshotManager.rootRepaintKey,
          child: ConnectivityOverlay(
            child: ShorebirdUpdateOverlay(
              child: ValueListenableBuilder<MaintenanceModel?>(
                valueListenable:
                    MaintenanceService.instance.maintenanceNotifier,
                builder: (context, maintenance, _) {
                  if (maintenance != null && maintenance.isMaintenanceActive) {
                    return const MaintenanceScreen();
                  }
                  return child ?? const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
