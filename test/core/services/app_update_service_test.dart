import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/core/constants/app_environment.dart';
import 'package:unity_app/core/models/app_version_model.dart';

void main() {
  group('AppVersionModel & evaluateAppUpdate', () {
    test('parses force: 1 correctly as force update', () {
      final json = {
        'latest_version': '2.0.0',
        'min_version': '1.0.0',
        'force': 1,
        'release_notes': 'Major update',
      };

      final model = AppVersionModel.fromJson(json);
      expect(model.isForce, true);
      expect(model.updateType, 'force');

      final state = evaluateAppUpdate(
        currentVersion: '1.8.9',
        config: model,
      );
      expect(state, AppUpdateState.forceUpdate);
    });

    test('parses force_update: 1 correctly as force update', () {
      final json = {
        'latest_version': '2.0.0',
        'min_version': '1.0.0',
        'force_update': 1,
      };

      final model = AppVersionModel.fromJson(json);
      expect(model.isForce, true);

      final state = evaluateAppUpdate(
        currentVersion: '1.8.9',
        config: model,
      );
      expect(state, AppUpdateState.forceUpdate);
    });

    test('parses is_force: 1 correctly as force update', () {
      final json = {
        'latest_version': '1.9.0',
        'is_force': 1,
      };

      final model = AppVersionModel.fromJson(json);
      expect(model.isForce, true);

      final state = evaluateAppUpdate(
        currentVersion: '1.8.9',
        config: model,
      );
      expect(state, AppUpdateState.forceUpdate);
    });

    test('targetStoreUrl falls back to AppEnvironment url when empty from backend', () {
      final json = {
        'latest_version': '2.0.0',
        'playstore_url': '',
        'appstore_url': '',
      };

      final model = AppVersionModel.fromJson(json);
      expect(model.targetStoreUrl.isNotEmpty, true);
      expect(
        model.targetStoreUrl,
        anyOf(
          equals(AppEnvironment.playStoreUrl),
          equals(AppEnvironment.appStoreUrl),
        ),
      );
    });

    test('extracts store url with play_store_url or store_url keys', () {
      final json = {
        'latest_version': '2.0.0',
        'play_store_url': 'https://custom-playstore.com/app',
      };

      final model = AppVersionModel.fromJson(json);
      expect(model.playStoreUrl, 'https://custom-playstore.com/app');
    });

    test('returns upToDate when installed version is latest and not forced', () {
      final json = {
        'latest_version': '1.8.9',
        'min_version': '1.0.0',
        'update_type': 'optional',
      };

      final model = AppVersionModel.fromJson(json);
      final state = evaluateAppUpdate(
        currentVersion: '1.8.9',
        config: model,
      );
      expect(state, AppUpdateState.upToDate);
    });
  });
}

