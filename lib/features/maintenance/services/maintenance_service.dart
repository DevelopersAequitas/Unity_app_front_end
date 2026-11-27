import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:unity_app/core/constants/api_endpoints.dart';
import 'package:unity_app/core/network/dio_client.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/core/services/deep_link_service.dart';
import '../data/models/maintenance_model.dart';

/// Singleton service that manages the app maintenance lifecycle:
/// - Polls maintenance status from backend on launch & resume
/// - Provides reactive state via [maintenanceNotifier]
/// - Automatically displays the non-dismissible [MaintenanceScreen] when active
/// - Auto-transitions from scheduled maintenance to active when start_time arrives
/// - Provides mock testing hooks: [testActiveNow], [testScheduledIn], and [reset]
class MaintenanceService with WidgetsBindingObserver {
  MaintenanceService._();
  static final MaintenanceService instance = MaintenanceService._();

  Dio? _dio;
  Timer? _pollTimer;
  Timer? _scheduledTransitionTimer;
  bool _isObserverRegistered = false;
  bool _isScreenOpen = false;
  bool _isMock = false;

  /// Reactive notifier for maintenance updates.
  final ValueNotifier<MaintenanceModel?> maintenanceNotifier =
      ValueNotifier<MaintenanceModel?>(null);

  /// Current maintenance data model (null if normal mode).
  MaintenanceModel? get currentMaintenance => maintenanceNotifier.value;

  /// True if active maintenance is currently blocking the app.
  bool get isMaintenanceActive =>
      maintenanceNotifier.value?.isMaintenanceActive ?? false;

  /// True if scheduled maintenance banner should be displayed.
  bool get isScheduled => maintenanceNotifier.value?.isScheduled ?? false;

  /// True if maintenance screen is currently pushed onto the navigator.
  bool get isScreenOpen => _isScreenOpen;

  /// Allows screen to update state flag directly.
  void setScreenOpen(bool isOpen) {
    _isScreenOpen = isOpen;
  }

  /// True if running under a dev mock test.
  bool get isMock => _isMock;

  /// Initialize service on app startup.
  Future<void> initialize({DioClient? dioClient}) async {
    _dio =
        dioClient?.dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiEndpoints.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

    if (!_isObserverRegistered) {
      WidgetsBinding.instance.addObserver(this);
      _isObserverRegistered = true;
    }

    _startPolling();

    // Perform initial check asynchronously without blocking main thread
    checkMaintenanceStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint(
        '[MaintenanceService] App resumed -> checking maintenance status',
      );
      checkMaintenanceStatus();
    }
  }

  /// Starts background polling (every 5 minutes, or adaptive if scheduled).
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!_isMock) {
        checkMaintenanceStatus();
      }
    });
  }

  /// Queries the public GET /app/maintenance endpoint.
  Future<MaintenanceModel?> checkMaintenanceStatus({bool force = false}) async {
    if (_isMock && !force) {
      return currentMaintenance;
    }

    try {
      final dioInstance =
          _dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          );

      final response = await dioInstance.get(
        ApiEndpoints.maintenance,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      _isMock = false;

      if (response.statusCode == 200 && response.data != null) {
        final dynamic raw = response.data;
        if (raw is Map<String, dynamic>) {
          final data = raw['data'];
          if (data == null) {
            // Case 3: Maintenance Off / Normal Mode ("data": null)
            _updateState(null);
            return null;
          } else if (data is Map<String, dynamic>) {
            final model = MaintenanceModel.fromJson(data);
            if (model.isCompletedOrNone) {
              // Case 3: status: "completed" / is_maintenance: false
              _updateState(null);
              return null;
            } else {
              _updateState(model);
              return model;
            }
          }
        }
      }

      _updateState(null);
      return null;
    } catch (e) {
      debugPrint(
        '[MaintenanceService] Notice: Maintenance endpoint check note: $e',
      );
      // Do not block normal operations if network is unreachable or endpoint not yet deployed
      return currentMaintenance;
    }
  }

  /// Updates state and manages screen navigation & timer transitions.
  void _updateState(MaintenanceModel? model) {
    maintenanceNotifier.value = model;

    if (model == null || model.isCompletedOrNone) {
      _scheduledTransitionTimer?.cancel();
      if (_isScreenOpen) {
        dismissMaintenanceScreen();
      }
      return;
    }

    if (model.isMaintenanceActive) {
      _scheduledTransitionTimer?.cancel();
      showMaintenanceScreen();
    } else if (model.isScheduled) {
      _setupScheduledTransition(model);
    }
  }

  /// Sets up an auto-transition to active when start_time is reached.
  void _setupScheduledTransition(MaintenanceModel model) {
    _scheduledTransitionTimer?.cancel();
    if (model.startTime == null) return;

    final remaining = model.startTime!.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      _transitionToActive(model);
    } else {
      _scheduledTransitionTimer = Timer(remaining, () {
        _transitionToActive(model);
      });
    }
  }

  void _transitionToActive(MaintenanceModel model) {
    debugPrint(
      '[MaintenanceService] Scheduled time arrived -> transitioning to active maintenance',
    );
    final activeModel = model.copyWith(status: 'active', isMaintenance: true);
    _updateState(activeModel);
  }

  /// Displays the full-screen non-dismissible maintenance screen.
  void showMaintenanceScreen() {
    if (_isScreenOpen) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = DeepLinkService.instance.navigatorKey.currentState;
      if (nav != null && !_isScreenOpen) {
        _isScreenOpen = true;
        nav.pushNamedAndRemoveUntil(AppRoutes.maintenance, (route) => false);
      }
    });
  }

  /// Dismisses the maintenance screen and navigates back to splash/initial route.
  void dismissMaintenanceScreen() {
    if (!_isScreenOpen) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = DeepLinkService.instance.navigatorKey.currentState;
      if (nav != null && _isScreenOpen) {
        _isScreenOpen = false;
        nav.pushNamedAndRemoveUntil(AppRoutes.splash, (route) => false);
      }
    });
  }

  // ==========================================
  // DEV & QA TESTING HELPERS
  // ==========================================

  /// Test 1: Lock the app immediately with active maintenance screen.
  static void testActiveNow({
    int durationMinutes = 30,
    String? title,
    String? message,
  }) {
    final now = DateTime.now();
    final model = MaintenanceModel(
      status: 'active',
      isMaintenance: true,
      title: title ?? "We’re under maintenance",
      message:
          message ??
          "We’re making a few improvements to the platform. The app will be back shortly. Thanks for waiting with us ❤️",
      startTime: now,
      endTime: now.add(Duration(minutes: durationMinutes)),
      durationMinutes: durationMinutes,
      supportEmail: 'support@peersglobal.com',
    );
    instance._isMock = true;
    instance._updateState(model);
  }

  /// Test 2: Trigger scheduled warning banner and auto-transition to active when startInMinutes passes.
  static void testScheduledIn({
    required int startInMinutes,
    required int durationMinutes,
    String? title,
    String? message,
  }) {
    final now = DateTime.now();
    final start = now.add(Duration(minutes: startInMinutes));
    final end = start.add(Duration(minutes: durationMinutes));

    final model = MaintenanceModel(
      status: 'scheduled',
      isMaintenance: false,
      title: title ?? "Scheduled Platform Upgrade",
      message:
          message ??
          "We will be performing scheduled server maintenance. The app will be temporarily unavailable during this window.",
      startTime: start,
      endTime: end,
      durationMinutes: durationMinutes,
      supportEmail: 'support@peersglobal.com',
    );
    instance._isMock = true;
    instance._updateState(model);
  }

  /// Test 3: Reset back to normal mode immediately.
  static void reset() {
    instance._isMock = false;
    instance._scheduledTransitionTimer?.cancel();
    instance._updateState(null);
  }

  void dispose() {
    if (_isObserverRegistered) {
      WidgetsBinding.instance.removeObserver(this);
      _isObserverRegistered = false;
    }
    _pollTimer?.cancel();
    _scheduledTransitionTimer?.cancel();
  }
}
