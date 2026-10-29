import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/app_config_service.dart';

/// Configuration model holding per-step toggles for every tutorial point.
class HomeTourStepConfig {
  final bool masterEnabled;
  final bool peers;
  final bool circles;
  final bool shorts;
  final bool impact;
  final bool directory;
  final bool askFlows;
  final bool quickActions;
  final bool timeline;

  const HomeTourStepConfig({
    this.masterEnabled = true,
    this.peers = true,
    this.circles = true,
    this.shorts = true,
    this.impact = true,
    this.directory = true,
    this.askFlows = true,
    this.quickActions = true,
    this.timeline = true,
  });

  bool get hasAnyStepEnabled =>
      masterEnabled &&
      (peers ||
          circles ||
          shorts ||
          impact ||
          directory ||
          askFlows ||
          quickActions ||
          timeline);

  factory HomeTourStepConfig.fromMap(Map<String, dynamic> map) {
    bool parseBool(dynamic val, bool fallback) {
      if (val == null) return fallback;
      if (val is bool) return val;
      if (val is num) return val != 0;
      final s = val.toString().trim().toLowerCase();
      if (s == 'true' || s == '1' || s == 'yes' || s == 'enabled') return true;
      if (s == 'false' || s == '0' || s == 'no' || s == 'disabled') return false;
      return fallback;
    }

    // Extract step sources (flexible schema support for backend):
    Map<String, dynamic> stepsMap = {};
    if (map['tutorial_steps'] is Map<String, dynamic>) {
      stepsMap = map['tutorial_steps'] as Map<String, dynamic>;
    } else if (map['tutorials'] is Map<String, dynamic> &&
        map['tutorials']['steps'] is Map<String, dynamic>) {
      stepsMap = map['tutorials']['steps'] as Map<String, dynamic>;
    } else if (map['steps'] is Map<String, dynamic>) {
      stepsMap = map['steps'] as Map<String, dynamic>;
    } else if (map['features'] is Map<String, dynamic>) {
      stepsMap = map['features'] as Map<String, dynamic>;
    } else {
      stepsMap = map;
    }

    // Master toggle check
    dynamic masterVal;
    if (map['tutorials'] is bool) {
      masterVal = map['tutorials'];
    } else if (map['tutorials'] is Map<String, dynamic>) {
      masterVal = map['tutorials']['enabled'] ?? map['tutorials']['is_enabled'];
    } else if (map['features'] is Map<String, dynamic>) {
      final features = map['features'] as Map<String, dynamic>;
      masterVal = features['tutorials'] ??
          features['home_tour'] ??
          features['tutorial'] ??
          features['showcase'];
    } else {
      masterVal = map['tutorials_enabled'] ??
          map['home_tour_enabled'] ??
          map['is_tutorial_enabled'] ??
          map['show_home_tour'] ??
          map['tutorials'];
    }

    return HomeTourStepConfig(
      masterEnabled: parseBool(masterVal, true),
      peers: parseBool(
        stepsMap['peers'] ??
            stepsMap['tutorial_peers'] ??
            stepsMap['show_peers'],
        true,
      ),
      circles: parseBool(
        stepsMap['circles'] ??
            stepsMap['tutorial_circles'] ??
            stepsMap['show_circles'],
        true,
      ),
      shorts: parseBool(
        stepsMap['shorts'] ??
            stepsMap['tutorial_shorts'] ??
            stepsMap['show_shorts'],
        true,
      ),
      impact: parseBool(
        stepsMap['impact'] ??
            stepsMap['tutorial_impact'] ??
            stepsMap['center_button'] ??
            stepsMap['highlights'],
        true,
      ),
      directory: parseBool(
        stepsMap['directory'] ??
            stepsMap['tutorial_directory'] ??
            stepsMap['directories'],
        true,
      ),
      askFlows: parseBool(
        stepsMap['ask_flows'] ??
            stepsMap['askFlows'] ??
            stepsMap['tutorial_ask_flows'] ??
            stepsMap['asks'],
        true,
      ),
      quickActions: parseBool(
        stepsMap['quick_actions'] ??
            stepsMap['quickActions'] ??
            stepsMap['tutorial_quick_actions'],
        true,
      ),
      timeline: parseBool(
        stepsMap['timeline'] ??
            stepsMap['tutorial_timeline'] ??
            stepsMap['community_timeline'],
        true,
      ),
    );
  }

  Map<String, dynamic> toMap() => {
        'masterEnabled': masterEnabled,
        'peers': peers,
        'circles': circles,
        'shorts': shorts,
        'impact': impact,
        'directory': directory,
        'askFlows': askFlows,
        'quickActions': quickActions,
        'timeline': timeline,
      };
}

/// Helper to manage the Spotlight Feature Tour for HomeScreen.
class HomeTourHelper {
  final GlobalKey peersKey = GlobalKey();
  final GlobalKey circlesKey = GlobalKey();
  final GlobalKey shortsKey = GlobalKey();
  final GlobalKey impactKey = GlobalKey();
  final GlobalKey timelineKey = GlobalKey();

  // Backward compatibility / optional additional tour keys
  GlobalKey get centerButtonKey => impactKey;
  final GlobalKey directoryKey = GlobalKey();
  final GlobalKey askFlowsKey = GlobalKey();
  final GlobalKey quickActionsKey = GlobalKey();

  /// Builds the dynamically filtered list of tour keys based on active step toggles.
  List<GlobalKey> getActiveTourKeys([HomeTourStepConfig? config]) {
    final cfg = config ?? currentConfig;
    if (!cfg.masterEnabled) return [];

    final list = <GlobalKey>[];
    if (cfg.peers) list.add(peersKey);
    if (cfg.circles) list.add(circlesKey);
    if (cfg.shorts) list.add(shortsKey);
    if (cfg.impact) list.add(impactKey);
    if (cfg.directory) list.add(directoryKey);
    if (cfg.askFlows) list.add(askFlowsKey);
    if (cfg.quickActions) list.add(quickActionsKey);
    if (cfg.timeline) list.add(timelineKey);
    return list;
  }

  /// Active tour keys getter (filtered dynamically by admin toggles)
  List<GlobalKey> get tourKeys => getActiveTourKeys();

  /// Cached step config in memory for instant (0ms) synchronous access.
  static HomeTourStepConfig _cachedConfig = const HomeTourStepConfig();
  static HomeTourStepConfig get currentConfig => _cachedConfig;

  static Future<Box> _getAuthBox() async {
    if (Hive.isBoxOpen(AppCacheBoxes.authBox)) {
      return Hive.box(AppCacheBoxes.authBox);
    }
    return await Hive.openBox(AppCacheBoxes.authBox);
  }

  /// Fetches the dynamic toggles from the Admin Control Panel (`/app-config`).
  /// 1. Reads local cache first for instant (0ms) response.
  /// 2. Fetches fresh config from API and updates local cache.
  static Future<HomeTourStepConfig> fetchTourConfig({
    bool forceRefresh = false,
  }) async {
    // 1. Instant local cache load
    try {
      final box = await _getAuthBox();
      final cached = box.get('home_tour_step_config');
      if (cached is Map) {
        _cachedConfig =
            HomeTourStepConfig.fromMap(Map<String, dynamic>.from(cached));
        AppConfigService.instance.isTutorialEnabled =
            _cachedConfig.masterEnabled;
      }
    } catch (_) {}

    // 2. Fetch fresh config from backend API
    try {
      final dioClient = DioClient();
      final response = await dioClient.dio.get(
        ApiEndpoints.appConfig,
        queryParameters: {'product': 'peers'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 && response.data != null) {
        final dynamic body = response.data;
        Map<String, dynamic>? dataMap;

        if (body is Map<String, dynamic>) {
          if (body['data'] is Map<String, dynamic>) {
            dataMap = body['data'] as Map<String, dynamic>;
          } else {
            dataMap = body;
          }
        }

        if (dataMap != null) {
          final newConfig = HomeTourStepConfig.fromMap(dataMap);
          _cachedConfig = newConfig;
          AppConfigService.instance.isTutorialEnabled = newConfig.masterEnabled;

          final box = await _getAuthBox();
          await box.put(
            'home_tour_step_config',
            newConfig.toMap(),
          );
          debugPrint(
            '[HomeTourHelper] Admin toggles updated: master=${newConfig.masterEnabled}, steps=${newConfig.toMap()}',
          );
          return newConfig;
        }
      }
    } catch (e) {
      debugPrint(
        '[HomeTourHelper] Error fetching tour config from ${ApiEndpoints.appConfig}: $e',
      );
    }

    return _cachedConfig;
  }

  /// Backward-compatible check for master admin toggle.
  static Future<bool> isTourEnabledByAdmin({bool forceRefresh = false}) async {
    final cfg = await fetchTourConfig(forceRefresh: forceRefresh);
    return cfg.masterEnabled && cfg.hasAnyStepEnabled;
  }

  /// TESTING FLAG: Set to true so the tour demo runs every single restart.
  /// Set to false when done testing to persist completion in cache.
  static const bool isTourTestingMode = false;

  static bool _hasSeenInMemory = false;

  /// Checks if the user has already seen, completed, or dismissed the home tour.
  static Future<bool> hasSeenTourAsync() async {
    if (isTourTestingMode) return false;
    if (_hasSeenInMemory) return true;
    try {
      final box = await _getAuthBox();
      final seen = box.get(
            AppCacheKeys.hasSeenHomeTour,
            defaultValue: false,
          ) ==
          true;
      if (seen) _hasSeenInMemory = true;
      return seen;
    } catch (_) {}
    return false;
  }

  /// Synchronous check fallback if box is already open.
  static bool hasSeenTour() {
    if (isTourTestingMode) return false;
    if (_hasSeenInMemory) return true;
    try {
      if (Hive.isBoxOpen(AppCacheBoxes.authBox)) {
        final seen = Hive.box(AppCacheBoxes.authBox).get(
              AppCacheKeys.hasSeenHomeTour,
              defaultValue: false,
            ) ==
            true;
        if (seen) _hasSeenInMemory = true;
        return seen;
      }
    } catch (_) {}
    return false;
  }

  /// Marks the home tour as completed and flushes to disk immediately.
  static Future<void> markTourSeen() async {
    if (isTourTestingMode) return;
    _hasSeenInMemory = true;
    try {
      final box = await _getAuthBox();
      await box.put(
        AppCacheKeys.hasSeenHomeTour,
        true,
      );
      await box.flush();
    } catch (_) {}
  }

  /// Resets the tour status (can be used for testing or from Settings).
  static Future<void> resetTour() async {
    _hasSeenInMemory = false;
    try {
      final box = await _getAuthBox();
      await box.put(
        AppCacheKeys.hasSeenHomeTour,
        false,
      );
      await box.flush();
    } catch (_) {}
  }

  /// Maps Showcase registry keys to real widget GlobalKeys mounted in the tree.
  /// (In showcaseview v5.x, the key passed to Showcase is not attached to the Element tree.)
  static final Map<GlobalKey, GlobalKey> _realWidgetKeys = {};

  /// Global callback invoked when a user taps a showcase target, tooltip, or barrier to advance.
  static VoidCallback? defaultOnNextTap;

  static GlobalKey _getRealKey(GlobalKey showcaseKey) {
    return _realWidgetKeys.putIfAbsent(showcaseKey, () => GlobalKey());
  }

  /// Returns the actual mounted [BuildContext] of the showcased child widget.
  static BuildContext? getTargetContext(GlobalKey showcaseKey) {
    return _realWidgetKeys[showcaseKey]?.currentContext;
  }

  /// Wraps a widget in a beautifully styled Showcase item.
  static Widget buildShowcase({
    required GlobalKey key,
    required String title,
    required String description,
    required Widget child,
    BorderRadius? borderRadius,
    EdgeInsets? targetPadding,
    ShapeBorder? targetShapeBorder,
    VoidCallback? onNextTap,
  }) {
    final effectiveOnNext = onNextTap ?? defaultOnNextTap;
    return Showcase(
      key: key,
      title: title,
      description: description,
      targetShapeBorder: targetShapeBorder ??
          RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(16),
          ),
      targetPadding: targetPadding ?? const EdgeInsets.all(4),
      tooltipBackgroundColor: const Color(0xFF141923), // Sleek app dark surface
      textColor: Colors.white,
      tooltipBorderRadius: BorderRadius.circular(16),
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 15.5,
        letterSpacing: -0.2,
      ),
      descTextStyle: const TextStyle(
        color: Color(0xFFCBD5E1), // Slate 300
        fontWeight: FontWeight.w400,
        fontSize: 13,
        height: 1.45,
      ),
      tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      targetTooltipGap: 10,
      movingAnimationDuration: const Duration(milliseconds: 280),
      onBarrierClick: effectiveOnNext,
      onToolTipClick: effectiveOnNext,
      onTargetClick: effectiveOnNext,
      disposeOnTap: effectiveOnNext != null ? false : null,
      child: KeyedSubtree(
        key: _getRealKey(key),
        child: child,
      ),
    );
  }
}
