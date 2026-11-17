import 'dart:async';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../cache/app_cache_keys.dart';
import '../cache/cache_store.dart';
import '../constants/api_endpoints.dart';
import '../models/user_activity_log_model.dart';
import '../network/dio_client.dart';

class UserActivityService {
  UserActivityService._();
  static final UserActivityService instance = UserActivityService._();

  DioClient? _dioClient;
  CacheStore? _cacheStore;

  String? _platformStr;
  String? _appVersion;
  Map<String, dynamic>? _deviceInfoMap;
  bool _isDeviceInfoLoaded = false;

  void init({
    required DioClient dioClient,
    CacheStore? cacheStore,
  }) {
    _dioClient = dioClient;
    _cacheStore = cacheStore;
    unawaited(_loadDeviceInfo());
  }

  Future<void> _loadDeviceInfo() async {
    if (_isDeviceInfoLoaded) return;
    try {
      if (kIsWeb) {
        _platformStr = 'web';
      } else if (Platform.isAndroid) {
        _platformStr = 'android';
      } else if (Platform.isIOS) {
        _platformStr = 'ios';
      } else if (Platform.isMacOS) {
        _platformStr = 'macos';
      } else if (Platform.isWindows) {
        _platformStr = 'windows';
      } else {
        _platformStr = 'unknown';
      }

      // App Version
      try {
        final pkg = await PackageInfo.fromPlatform();
        _appVersion = pkg.version;
      } catch (_) {
        _appVersion = '1.0.0';
      }

      // Device Info
      try {
        final plugin = DeviceInfoPlugin();
        if (!kIsWeb && Platform.isAndroid) {
          final android = await plugin.androidInfo;
          _deviceInfoMap = {
            'brand': android.manufacturer,
            'model': android.model,
            'os_version': 'Android ${android.version.release}',
            'sdk_int': android.version.sdkInt,
          };
        } else if (!kIsWeb && Platform.isIOS) {
          final ios = await plugin.iosInfo;
          _deviceInfoMap = {
            'brand': 'Apple',
            'model': ios.utsname.machine,
            'os_version': '${ios.systemName} ${ios.systemVersion}',
          };
        } else {
          _deviceInfoMap = {
            'platform': _platformStr,
          };
        }
      } catch (e) {
        _deviceInfoMap = {'platform': _platformStr};
      }

      _isDeviceInfoLoaded = true;
    } catch (e) {
      debugPrint('[UserActivityService] Warning loading device info: $e');
    }
  }

  /// Fire-and-forget asynchronous logger. Never blocks the calling thread or throws exceptions.
  void log({
    required String activityType,
    String? action,
    String? description,
    String? module,
    String status = 'success',
    Map<String, dynamic>? properties,
    String? userId,
  }) {
    unawaited(_sendActivityLog(
      activityType: activityType,
      action: action,
      description: description,
      module: module,
      status: status,
      properties: properties,
      userId: userId,
    ));
  }

  Future<void> _sendActivityLog({
    required String activityType,
    String? action,
    String? description,
    String? module,
    String status = 'success',
    Map<String, dynamic>? properties,
    String? userId,
  }) async {
    if (_dioClient == null) return;

    if (!_isDeviceInfoLoaded) {
      await _loadDeviceInfo();
    }

    try {
      final payload = <String, dynamic>{
        'activity_type': activityType,
        if (action != null) 'action': action,
        if (description != null) 'description': description,
        if (module != null) 'module': module,
        'status': status,
        if (_platformStr != null) 'platform': _platformStr,
        if (_appVersion != null) 'app_version': _appVersion,
        if (_deviceInfoMap != null) 'device_info': _deviceInfoMap,
        if (properties != null && properties.isNotEmpty) 'properties': properties,
        if (userId != null && userId.isNotEmpty) 'user_id': userId,
      };

      final response = await _dioClient!.dio.post(
        ApiEndpoints.userActivityLogs,
        data: payload,
      );

      if (kDebugMode) {
        debugPrint(
          '[UserActivityService] Logged [$activityType -> $action]: status ${response.statusCode}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UserActivityService] Warning sending activity log: $e');
      }
    }
  }

  // =========================================================================
  // Convenience Methods
  // =========================================================================

  /// Log user login / authentication event
  void logLogin({
    required String authMethod,
    String? userId,
    Map<String, dynamic>? extra,
  }) {
    log(
      activityType: 'login',
      action: 'auth.login.success',
      description: 'User successfully logged in via $authMethod',
      module: 'auth',
      status: 'success',
      userId: userId,
      properties: {
        'auth_method': authMethod,
        if (extra != null) ...extra,
      },
    );
  }

  /// Log user logout
  void logLogout({String? userId}) {
    log(
      activityType: 'logout',
      action: 'auth.logout.success',
      description: 'User logged out',
      module: 'auth',
      status: 'success',
      userId: userId,
    );
  }

  /// Log security alert (e.g. invalid PIN attempts, failed biometric)
  void logSecurityAlert({
    required String action,
    required String description,
    String module = 'security',
    String status = 'warning',
    Map<String, dynamic>? properties,
  }) {
    log(
      activityType: 'security_alert',
      action: action,
      description: description,
      module: module,
      status: status,
      properties: properties,
    );
  }

  /// Log screen view / user navigation
  void logScreenView({
    required String screenName,
    String? module,
    Map<String, dynamic>? properties,
  }) {
    log(
      activityType: 'screen_view',
      action: 'navigation.$screenName',
      description: 'User viewed $screenName',
      module: module ?? 'navigation',
      status: 'success',
      properties: {
        'screen_name': screenName,
        if (properties != null) ...properties,
      },
    );
  }

  /// Log sensitive user action (e.g. password change, profile change, payment)
  void logSensitiveAction({
    required String action,
    required String description,
    String? module,
    Map<String, dynamic>? properties,
  }) {
    log(
      activityType: 'sensitive_action',
      action: action,
      description: description,
      module: module,
      status: 'success',
      properties: properties,
    );
  }

  /// Fetch past activity logs for the authenticated user
  Future<List<UserActivityLogModel>> getUserActivityLogs({
    int page = 1,
    int perPage = 20,
    String? activityType,
  }) async {
    if (_dioClient == null) return [];

    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
        if (activityType != null && activityType.isNotEmpty)
          'activity_type': activityType,
      };

      final response = await _dioClient!.dio.get(
        ApiEndpoints.userActivityLogs,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        List<dynamic> list = [];
        if (data is Map<String, dynamic>) {
          if (data['data'] is List) {
            list = data['data'] as List;
          } else if (data['data'] is Map<String, dynamic> &&
              data['data']['data'] is List) {
            list = data['data']['data'] as List;
          } else if (data['logs'] is List) {
            list = data['logs'] as List;
          }
        } else if (data is List) {
          list = data;
        }

        return list
            .whereType<Map<String, dynamic>>()
            .map((e) => UserActivityLogModel.fromJson(e))
            .toList();
      }
    } catch (e) {
      debugPrint('[UserActivityService] Error fetching activity logs: $e');
    }
    return [];
  }
}
