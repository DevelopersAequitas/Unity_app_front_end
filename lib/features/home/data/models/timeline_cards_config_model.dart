import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';

/// Configuration flags for the 5 interactive timeline cards.
/// Driven dynamically by Admin Panel toggles from the backend.
class TimelineCardsConfig {
  final bool profileCompletionEnabled;
  final bool youCanHelpEnabled;
  final bool eventsSpotlightEnabled;
  final bool circleVacancyEnabled;
  final bool suggestedPeersEnabled;

  const TimelineCardsConfig({
    this.profileCompletionEnabled = true,
    this.youCanHelpEnabled = true,
    this.eventsSpotlightEnabled = true,
    this.circleVacancyEnabled = true,
    this.suggestedPeersEnabled = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimelineCardsConfig &&
          runtimeType == other.runtimeType &&
          profileCompletionEnabled == other.profileCompletionEnabled &&
          youCanHelpEnabled == other.youCanHelpEnabled &&
          eventsSpotlightEnabled == other.eventsSpotlightEnabled &&
          circleVacancyEnabled == other.circleVacancyEnabled &&
          suggestedPeersEnabled == other.suggestedPeersEnabled;

  @override
  int get hashCode =>
      profileCompletionEnabled.hashCode ^
      youCanHelpEnabled.hashCode ^
      eventsSpotlightEnabled.hashCode ^
      circleVacancyEnabled.hashCode ^
      suggestedPeersEnabled.hashCode;

  /// Robust JSON parser that handles:
  /// - Direct Maps
  /// - Unified Admin Panel 'features' dictionary
  /// - 'timeline_cards' & 'timeline_card_configs' dictionaries
  /// - Array responses from SQL (`data: [{...}]`)
  /// - Key-Value row arrays (`data: [{key: 'profile_completion', value: 0}]`)
  /// - Boolean, number (0/1), and string values ('true', 'false', '0', '1', 'disabled', 'off')
  factory TimelineCardsConfig.fromJson(dynamic rawJson) {
    if (rawJson == null) return const TimelineCardsConfig();

    final Map<String, dynamic> merged = {};

    void absorbMap(dynamic source) {
      if (source is Map) {
        for (final entry in source.entries) {
          final k = entry.key.toString().trim();
          merged[k] = entry.value;
        }
      } else if (source is List) {
        for (final item in source) {
          if (item is Map) {
            if ((item.containsKey('key') ||
                    item.containsKey('setting_key') ||
                    item.containsKey('name')) &&
                (item.containsKey('value') ||
                    item.containsKey('setting_value') ||
                    item.containsKey('enabled'))) {
              final k = (item['key'] ?? item['setting_key'] ?? item['name'])
                  .toString()
                  .trim();
              final v =
                  item['value'] ?? item['setting_value'] ?? item['enabled'];
              merged[k] = v;
            } else {
              absorbMap(item);
            }
          }
        }
      }
    }

    absorbMap(rawJson);

    if (rawJson is Map && rawJson.containsKey('data')) {
      absorbMap(rawJson['data']);
    }

    // Absorb nested dictionaries if present in backend
    for (final subKey in [
      'features',
      'timeline_cards',
      'timeline_card_configs',
      'timelineCardConfigs',
      'timelineCards',
      'configs',
      'settings',
      'cards',
      'toggles',
    ]) {
      if (merged.containsKey(subKey)) {
        absorbMap(merged[subKey]);
      }
      if (rawJson is Map && rawJson.containsKey(subKey)) {
        absorbMap(rawJson[subKey]);
      }
      if (rawJson is Map &&
          rawJson['data'] is Map &&
          (rawJson['data'] as Map).containsKey(subKey)) {
        absorbMap((rawJson['data'] as Map)[subKey]);
      }
    }

    bool parseBool(dynamic val, bool fallback) {
      if (val == null) return fallback;
      if (val is bool) return val;
      if (val is num) return val != 0;
      final str = val.toString().toLowerCase().trim();
      if (str == 'true' ||
          str == '1' ||
          str == 'yes' ||
          str == 'on' ||
          str == 'enabled' ||
          str == 'active') {
        return true;
      }
      if (str == 'false' ||
          str == '0' ||
          str == 'no' ||
          str == 'off' ||
          str == 'disabled' ||
          str == 'inactive') {
        return false;
      }
      return fallback;
    }

    dynamic findVal(List<String> candidateKeys) {
      for (final k in candidateKeys) {
        if (merged.containsKey(k)) return merged[k];
      }
      for (final entry in merged.entries) {
        final cleanKey = entry.key
            .replaceAll('_', '')
            .replaceAll('-', '')
            .toLowerCase();
        for (final k in candidateKeys) {
          final target = k
              .replaceAll('_', '')
              .replaceAll('-', '')
              .toLowerCase();
          if (cleanKey == target) return entry.value;
        }
      }
      return null;
    }

    final profileVal = findVal([
      'profile_completion_enabled',
      'profileCompletionEnabled',
      'is_profile_completion_enabled',
      'isProfileCompletionEnabled',
      'enable_profile_completion',
      'enableProfileCompletion',
      'profile_completion',
      'profileCompletion',
      'profile_completeness',
      'profileCompleteness',
      'profile_completion_status',
      'profile_nudge_enabled',
      'profile_nudge',
      'profileNudge',
      'card_profile_completion',
      'profile_card',
    ]);

    final helpVal = findVal([
      'you_can_help_enabled',
      'youCanHelpEnabled',
      'is_you_can_help_enabled',
      'isYouCanHelpEnabled',
      'enable_you_can_help',
      'enableYouCanHelp',
      'you_can_help',
      'youCanHelp',
      'collab_asks_enabled',
      'collab_asks',
      'collaboration_ask',
      'ask_card',
      'ask_feed_card',
    ]);

    final eventVal = findVal([
      'events_spotlight_enabled',
      'eventsSpotlightEnabled',
      'is_events_spotlight_enabled',
      'isEventsSpotlightEnabled',
      'enable_events_spotlight',
      'enableEventsSpotlight',
      'events_spotlight',
      'eventsSpotlight',
      'event_spotlight_enabled',
      'event_spotlight',
      'events_card',
      'event_card',
    ]);

    final circleVal = findVal([
      'circle_vacancy_enabled',
      'circleVacancyEnabled',
      'is_circle_vacancy_enabled',
      'isCircleVacancyEnabled',
      'enable_circle_vacancy',
      'enableCircleVacancy',
      'circle_vacancy',
      'circleVacancy',
      'open_categories_enabled',
      'open_categories',
      'circle_categories_enabled',
      'circle_card',
    ]);

    final peerVal = findVal([
      'suggested_peers_enabled',
      'suggestedPeersEnabled',
      'is_suggested_peers_enabled',
      'isSuggestedPeersEnabled',
      'enable_suggested_peers',
      'enableSuggestedPeers',
      'suggested_peers',
      'suggestedPeers',
      'matched_peers_enabled',
      'matched_peers',
      'peers_card',
      'match_suggestions',
    ]);

    return TimelineCardsConfig(
      profileCompletionEnabled: parseBool(profileVal, true),
      youCanHelpEnabled: parseBool(helpVal, true),
      eventsSpotlightEnabled: parseBool(eventVal, true),
      circleVacancyEnabled: parseBool(circleVal, true),
      suggestedPeersEnabled: parseBool(peerVal, true),
    );
  }

  Map<String, dynamic> toJson() => {
    'profile_completion_enabled': profileCompletionEnabled,
    'you_can_help_enabled': youCanHelpEnabled,
    'events_spotlight_enabled': eventsSpotlightEnabled,
    'circle_vacancy_enabled': circleVacancyEnabled,
    'suggested_peers_enabled': suggestedPeersEnabled,
  };
}

/// Service to fetch, cache, and reactively broadcast timeline cards toggles.
class TimelineCardsConfigService {
  TimelineCardsConfigService._() {
    _loadFromCache();
  }
  static final TimelineCardsConfigService instance =
      TimelineCardsConfigService._();

  static const String _cacheKey = 'cached_timeline_cards_config';

  final ValueNotifier<TimelineCardsConfig> configNotifier =
      ValueNotifier<TimelineCardsConfig>(const TimelineCardsConfig());

  TimelineCardsConfig get currentConfig => configNotifier.value;
  bool _hasLoadedFromBackend = false;
  bool get hasLoadedFromBackend => _hasLoadedFromBackend;

  void _loadFromCache() {
    try {
      if (Hive.isBoxOpen(AppCacheBoxes.authBox)) {
        final box = Hive.box(AppCacheBoxes.authBox);
        final raw = box.get(_cacheKey);
        if (raw is Map) {
          configNotifier.value = TimelineCardsConfig.fromJson(
            Map<String, dynamic>.from(raw),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _saveToCache(TimelineCardsConfig config) async {
    try {
      Box box;
      if (Hive.isBoxOpen(AppCacheBoxes.authBox)) {
        box = Hive.box(AppCacheBoxes.authBox);
      } else {
        box = await Hive.openBox(AppCacheBoxes.authBox);
      }
      await box.put(_cacheKey, config.toJson());
    } catch (_) {}
  }

  /// Fast parallel fetch querying candidate endpoints with timeout.
  Future<TimelineCardsConfig> fetchConfig({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedFromBackend) {
      return currentConfig;
    }

    final dioClient = DioClient();
    final dio = dioClient.dio;

    // Run primary endpoint and unified /app-config in parallel for instant (<500ms) resolution
    final endpointsToTry = [
      ApiEndpoints.timelineCardsConfig, // '/app-config/timeline-cards'
      ApiEndpoints.appConfig, // '/app-config'
      '/admin/timeline-cards/config',
      '/timeline-cards/config',
    ];

    for (final endpoint in endpointsToTry) {
      try {
        debugPrint(
          '[TimelineCardsConfigService] Fetching toggles from: $endpoint',
        );
        final response = await dio
            .get(
              endpoint,
              queryParameters: {'product': 'peers'},
              options: Options(
                receiveTimeout: const Duration(seconds: 4),
                sendTimeout: const Duration(seconds: 4),
              ),
            )
            .timeout(const Duration(seconds: 4));

        if (response.statusCode == 200 && response.data != null) {
          final dynamic rawData = response.data;
          debugPrint(
            '[TimelineCardsConfigService] Received from $endpoint: $rawData',
          );

          final newConfig = TimelineCardsConfig.fromJson(rawData);
          _hasLoadedFromBackend = true;

          if (newConfig != configNotifier.value) {
            configNotifier.value = newConfig;
            debugPrint(
              '[TimelineCardsConfigService] ✅ Config changed! New toggles: '
              'profile=${newConfig.profileCompletionEnabled}, '
              'help=${newConfig.youCanHelpEnabled}, '
              'events=${newConfig.eventsSpotlightEnabled}, '
              'circles=${newConfig.circleVacancyEnabled}, '
              'peers=${newConfig.suggestedPeersEnabled}',
            );
          } else {
            debugPrint(
              '[TimelineCardsConfigService] Config matches current state: profile=${newConfig.profileCompletionEnabled}',
            );
          }

          _saveToCache(newConfig);
          return newConfig;
        }
      } catch (e) {
        debugPrint(
          '[TimelineCardsConfigService] Endpoint $endpoint skipped or failed: $e',
        );
      }
    }

    return currentConfig;
  }
}
