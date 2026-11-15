import 'dart:io';
import 'package:flutter/foundation.dart';
import '../constants/app_environment.dart';

enum AppUpdateState {
  upToDate,
  optionalUpdate,
  forceUpdate,
}

class AppVersionModel {
  final String latestVersion;
  final String minVersion;
  final String updateType;
  final bool isActive;
  final bool isForce;
  final String playStoreUrl;
  final String appStoreUrl;
  final String releaseNotes;
  final String? latestVersionAndroid;
  final String? latestVersionIos;

  const AppVersionModel({
    required this.latestVersion,
    required this.minVersion,
    required this.updateType,
    required this.isActive,
    this.isForce = false,
    required this.playStoreUrl,
    required this.appStoreUrl,
    required this.releaseNotes,
    this.latestVersionAndroid,
    this.latestVersionIos,
  });

  factory AppVersionModel.fromJson(Map<String, dynamic> json) {
    final rawForce = json['force'] ??
        json['force_update'] ??
        json['is_force'] ??
        json['is_force_update'] ??
        json['isForce'] ??
        json['isForceUpdate'];

    final bool isForceVal = rawForce == 1 ||
        rawForce == '1' ||
        rawForce == true ||
        rawForce == 'true' ||
        (json['update_type']?.toString().toLowerCase().trim() == 'force') ||
        (json['update_type']?.toString().toLowerCase().trim() == 'mandatory');

    final rawPlayStoreUrl = (json['playstore_url'] ??
            json['play_store_url'] ??
            json['google_play_url'] ??
            json['playStoreUrl'] ??
            json['android_url'] ??
            json['store_url'] ??
            json['url'] ??
            '')
        .toString()
        .trim();

    final rawAppStoreUrl = (json['appstore_url'] ??
            json['app_store_url'] ??
            json['apple_store_url'] ??
            json['appStoreUrl'] ??
            json['ios_url'] ??
            json['store_url'] ??
            json['url'] ??
            '')
        .toString()
        .trim();

    return AppVersionModel(
      latestVersion: (json['latest_version'] ??
              json['latestVersion'] ??
              json['version'] ??
              json['app_version'] ??
              '1.0.0')
          .toString()
          .trim(),
      minVersion: (json['min_version'] ??
              json['minVersion'] ??
              json['minimum_version'] ??
              '1.0.0')
          .toString()
          .trim(),
      updateType: isForceVal
          ? 'force'
          : (json['update_type'] ?? json['updateType'] ?? 'optional')
              .toString()
              .toLowerCase()
              .trim(),
      isActive: json['is_active'] == null
          ? true
          : (json['is_active'] == true ||
              json['is_active'] == 1 ||
              json['is_active'] == '1' ||
              json['is_active'] == 'true'),
      isForce: isForceVal,
      playStoreUrl: rawPlayStoreUrl,
      appStoreUrl: rawAppStoreUrl,
      releaseNotes: (json['release_notes'] ??
              json['releaseNotes'] ??
              json['notes'] ??
              json['description'] ??
              json['message'] ??
              '')
          .toString()
          .trim(),
      latestVersionAndroid: (json['latest_version_android'] ??
              json['latestVersionAndroid'])
          ?.toString()
          .trim(),
      latestVersionIos:
          (json['latest_version_ios'] ?? json['latestVersionIos'])
              ?.toString()
              .trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'latest_version': latestVersion,
        'min_version': minVersion,
        'update_type': updateType,
        'is_active': isActive,
        'is_force': isForce,
        'playstore_url': playStoreUrl,
        'appstore_url': appStoreUrl,
        'release_notes': releaseNotes,
        'latest_version_android': latestVersionAndroid,
        'latest_version_ios': latestVersionIos,
      };

  String get effectiveLatestVersion {
    if (!kIsWeb && Platform.isIOS && latestVersionIos != null && latestVersionIos!.isNotEmpty) {
      return latestVersionIos!;
    }
    if (!kIsWeb && Platform.isAndroid && latestVersionAndroid != null && latestVersionAndroid!.isNotEmpty) {
      return latestVersionAndroid!;
    }
    return latestVersion;
  }

  String get targetStoreUrl {
    final isIos = !kIsWeb && Platform.isIOS;
    if (isIos) {
      if (appStoreUrl.isNotEmpty) return appStoreUrl;
      return AppEnvironment.appStoreUrl;
    }
    if (playStoreUrl.isNotEmpty) return playStoreUrl;
    return AppEnvironment.playStoreUrl;
  }
}

/// Compares two semantic version strings (e.g. "1.8.2" vs "1.2.0").
/// Returns -1 if v1 < v2, 1 if v1 > v2, 0 if v1 == v2.
int compareSemVer(String v1, String v2) {
  final p1 = _normalizeSemVer(v1);
  final p2 = _normalizeSemVer(v2);

  for (int i = 0; i < 3; i++) {
    if (p1[i] < p2[i]) return -1;
    if (p1[i] > p2[i]) return 1;
  }
  return 0;
}

List<int> _normalizeSemVer(String v) {
  final clean = v.split('+').first.trim().replaceFirst(RegExp(r'^[vV]'), '');
  final parts = clean.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  while (parts.length < 3) {
    parts.add(0);
  }
  return parts.take(3).toList();
}

/// Evaluates update requirement based on current installed version and backend config.
AppUpdateState evaluateAppUpdate({
  required String currentVersion,
  required AppVersionModel config,
}) {
  if (!config.isActive) {
    return AppUpdateState.upToDate;
  }

  final targetLatest = config.effectiveLatestVersion;
  final targetMin = config.minVersion;

  final isBelowMin = compareSemVer(currentVersion, targetMin) < 0;
  final isBelowLatest = compareSemVer(currentVersion, targetLatest) < 0;
  final isForce = config.isForce ||
      config.updateType.toLowerCase() == 'force' ||
      config.updateType.toLowerCase() == 'mandatory';

  // 1. Force update if below min_version OR (below latest_version AND isForce)
  // Or if force=1 is explicitly commanded by backend and a different version is published
  if (isBelowMin || (isBelowLatest && isForce) || (isForce && targetLatest.isNotEmpty && targetLatest != currentVersion)) {
    return AppUpdateState.forceUpdate;
  }

  // 2. Optional update if below latest_version
  if (isBelowLatest) {
    return AppUpdateState.optionalUpdate;
  }

  return AppUpdateState.upToDate;
}
