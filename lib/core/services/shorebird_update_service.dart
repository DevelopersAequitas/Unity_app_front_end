import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:restart_app/restart_app.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

enum ShorebirdStatus {
  idle,
  checking,
  updateAvailable,
  downloading,
  restartRequired,
  upToDate,
  unavailable,
  error,
}

class ShorebirdState {
  final ShorebirdStatus status;
  final int? currentPatchNumber;
  final String? message;
  final String? errorMessage;

  const ShorebirdState({
    required this.status,
    this.currentPatchNumber,
    this.message,
    this.errorMessage,
  });

  bool get isRestartRequired => status == ShorebirdStatus.restartRequired;
  bool get isUpdateAvailable => status == ShorebirdStatus.updateAvailable;
  bool get isDownloading => status == ShorebirdStatus.downloading;
  bool get isChecking => status == ShorebirdStatus.checking;
  bool get isUpToDate => status == ShorebirdStatus.upToDate;
}

class ShorebirdUpdateService {
  ShorebirdUpdateService._();
  static final ShorebirdUpdateService instance = ShorebirdUpdateService._();

  final ShorebirdUpdater _updater = ShorebirdUpdater();

  final ValueNotifier<ShorebirdState> stateNotifier =
      ValueNotifier<ShorebirdState>(
    const ShorebirdState(status: ShorebirdStatus.idle),
  );

  ShorebirdState get currentState => stateNotifier.value;
  bool get isAvailable => _updater.isAvailable;
  int? _currentPatchNumber;
  int? get currentPatchNumber => _currentPatchNumber;

  bool _isInitialized = false;

  /// Initializes Shorebird status and reads currently active patch.
  Future<void> initialize({bool autoCheckAndDownload = true}) async {
    if (_isInitialized) return;
    _isInitialized = true;

    if (!_updater.isAvailable) {
      debugPrint(
          '[ShorebirdUpdateService] Shorebird is not available in this build.');
      stateNotifier.value = const ShorebirdState(
        status: ShorebirdStatus.unavailable,
        message: 'Shorebird unavailable (Debug/Simulator)',
      );
      return;
    }

    try {
      final patch = await _updater.readCurrentPatch();
      _currentPatchNumber = patch?.number;
      debugPrint(
          '[ShorebirdUpdateService] Initialized. Current Patch: #$_currentPatchNumber');

      stateNotifier.value = ShorebirdState(
        status: ShorebirdStatus.idle,
        currentPatchNumber: _currentPatchNumber,
      );

      if (autoCheckAndDownload) {
        // Run check after a short delay so app startup is never blocked
        Future.delayed(const Duration(seconds: 3), () {
          checkForUpdateAndApply(silent: true);
        });
      }
    } catch (e) {
      debugPrint('[ShorebirdUpdateService] Init error: $e');
    }
  }

  /// Checks for update. If found and [autoDownload] is true, downloads it.
  Future<ShorebirdState> checkForUpdateAndApply({
    bool silent = false,
    bool autoDownload = true,
  }) async {
    if (!_updater.isAvailable) {
      final state = const ShorebirdState(
        status: ShorebirdStatus.unavailable,
        message: 'Shorebird updater is not available.',
      );
      stateNotifier.value = state;
      return state;
    }

    stateNotifier.value = ShorebirdState(
      status: ShorebirdStatus.checking,
      currentPatchNumber: _currentPatchNumber,
      message: 'Checking for latest patches...',
    );

    try {
      final updateStatus = await _updater.checkForUpdate();
      debugPrint('[ShorebirdUpdateService] Check status: $updateStatus');

      switch (updateStatus) {
        case UpdateStatus.outdated:
          if (autoDownload) {
            return await downloadUpdate();
          } else {
            final state = ShorebirdState(
              status: ShorebirdStatus.updateAvailable,
              currentPatchNumber: _currentPatchNumber,
              message: 'A new update patch is available to download.',
            );
            stateNotifier.value = state;
            return state;
          }

        case UpdateStatus.restartRequired:
          final state = ShorebirdState(
            status: ShorebirdStatus.restartRequired,
            currentPatchNumber: _currentPatchNumber,
            message: 'Update downloaded! Restart app to apply.',
          );
          stateNotifier.value = state;
          return state;

        case UpdateStatus.upToDate:
          final state = ShorebirdState(
            status: ShorebirdStatus.upToDate,
            currentPatchNumber: _currentPatchNumber,
            message: _currentPatchNumber != null
                ? 'Running latest patch #$_currentPatchNumber'
                : 'App is running latest base version',
          );
          stateNotifier.value = state;
          return state;

        case UpdateStatus.unavailable:
          final state = const ShorebirdState(
            status: ShorebirdStatus.unavailable,
            message: 'Shorebird update unavailable for this build.',
          );
          stateNotifier.value = state;
          return state;
      }
    } catch (e) {
      debugPrint('[ShorebirdUpdateService] Check error: $e');
      final state = ShorebirdState(
        status: ShorebirdStatus.error,
        currentPatchNumber: _currentPatchNumber,
        errorMessage: 'Failed to check updates: $e',
      );
      stateNotifier.value = state;
      return state;
    }
  }

  /// Downloads the available update patch.
  Future<ShorebirdState> downloadUpdate() async {
    if (!_updater.isAvailable) {
      return stateNotifier.value;
    }

    stateNotifier.value = ShorebirdState(
      status: ShorebirdStatus.downloading,
      currentPatchNumber: _currentPatchNumber,
      message: 'Downloading latest update patch...',
    );

    try {
      await _updater.update();
      debugPrint(
          '[ShorebirdUpdateService] Patch downloaded successfully! Restart required.');

      final state = ShorebirdState(
        status: ShorebirdStatus.restartRequired,
        currentPatchNumber: _currentPatchNumber,
        message: 'Update downloaded! Restart app to apply changes.',
      );
      stateNotifier.value = state;
      return state;
    } catch (e) {
      debugPrint('[ShorebirdUpdateService] Download error: $e');
      final state = ShorebirdState(
        status: ShorebirdStatus.error,
        currentPatchNumber: _currentPatchNumber,
        errorMessage: 'Failed to download patch: $e',
      );
      stateNotifier.value = state;
      return state;
    }
  }

  /// Restarts the Flutter app to apply the newly downloaded patch immediately.
  Future<void> restartApp() async {
    try {
      debugPrint('[ShorebirdUpdateService] Triggering app restart...');
      // 1. Dispatch launch intent for fresh instance
      Restart.restartApp();
      // 2. Allow intent time to queue with the Android OS
      await Future.delayed(const Duration(milliseconds: 250));
      // 3. Kill current Linux process so the Dart VM memory is flushed and reloaded with the patch
      exit(0);
    } catch (e) {
      debugPrint('[ShorebirdUpdateService] Restart error: $e');
      try {
        exit(0);
      } catch (_) {}
    }
  }

  /// Formatted version string including patch number if any.
  String formatVersionWithPatch(String baseVersion) {
    if (_currentPatchNumber != null) {
      return '$baseVersion (Patch #$_currentPatchNumber)';
    }
    return baseVersion;
  }

  /// Helper to test and preview the entire update UI & restart flow in Debug mode.
  Future<void> simulateUpdateFlowForDebug() async {
    stateNotifier.value = ShorebirdState(
      status: ShorebirdStatus.checking,
      currentPatchNumber: _currentPatchNumber ?? 1,
      message: '[Debug Test] Checking for update...',
    );

    await Future.delayed(const Duration(seconds: 1));

    stateNotifier.value = ShorebirdState(
      status: ShorebirdStatus.downloading,
      currentPatchNumber: _currentPatchNumber ?? 1,
      message: '[Debug Test] Downloading patch update...',
    );

    await Future.delayed(const Duration(seconds: 2));

    stateNotifier.value = const ShorebirdState(
      status: ShorebirdStatus.restartRequired,
      currentPatchNumber: 2,
      message: '[Debug Test] Update downloaded! Restart required.',
    );
  }
}
