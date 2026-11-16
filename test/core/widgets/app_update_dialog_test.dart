import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/core/models/app_version_model.dart';
import 'package:unity_app/core/services/app_update_service.dart';
import 'package:unity_app/core/widgets/app_update_dialog.dart';

void main() {
  group('AppUpdateDialog', () {
    testWidgets('shows dismiss button and allows closing when isManualCheck is true even on force update',
        (tester) async {
      const config = AppVersionModel(
        latestVersion: '2.0.0',
        minVersion: '1.0.0',
        updateType: 'force',
        isActive: true,
        isForce: true,
        playStoreUrl: 'https://play.google.com/store',
        appStoreUrl: 'https://apps.apple.com',
        releaseNotes: 'Security improvements',
      );

      const result = AppUpdateResult(
        state: AppUpdateState.forceUpdate,
        currentVersion: '1.8.9',
        config: config,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppUpdateDialog(
              result: result,
              isManualCheck: true,
            ),
          ),
        ),
      );

      // Should render the Later button because isManualCheck is true (does not block menu screen)
      expect(find.text('Later'), findsOneWidget);
      expect(find.text('Update Now'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('hides Later button when isManualCheck is false and update is forced',
        (tester) async {
      const config = AppVersionModel(
        latestVersion: '2.0.0',
        minVersion: '1.0.0',
        updateType: 'force',
        isActive: true,
        isForce: true,
        playStoreUrl: 'https://play.google.com/store',
        appStoreUrl: 'https://apps.apple.com',
        releaseNotes: 'Security improvements',
      );

      const result = AppUpdateResult(
        state: AppUpdateState.forceUpdate,
        currentVersion: '1.8.9',
        config: config,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppUpdateDialog(
              result: result,
              isManualCheck: false,
            ),
          ),
        ),
      );

      // On startup mandatory update, Later and close button should be hidden
      expect(find.text('Later'), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(find.text('Update Now'), findsOneWidget);
    });
  });
}

