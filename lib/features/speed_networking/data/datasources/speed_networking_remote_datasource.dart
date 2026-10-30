import 'package:dio/dio.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/cache_store.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/peer_profile_model.dart';
import '../models/speed_networking_event_model.dart';
import '../models/speed_networking_heartbeat_model.dart';
import '../models/speed_networking_match_model.dart';
import '../models/speed_networking_summary_model.dart';

abstract class SpeedNetworkingRemoteDataSource {
  Future<SpeedNetworkingEventModel?> getActiveEvent();
  Future<SpeedNetworkingEventModel?> getEventDetails(String eventId);
  Future<SpeedNetworkingMatchModel> joinEvent(String eventId);
  Future<Map<String, dynamic>> registerEvent(String eventId);
  Future<bool> verifyPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
  Future<SpeedNetworkingHeartbeatModel> sendHeartbeat(
    String eventId, {
    String? userStatus,
    int? breakRemainingSeconds,
  });
  Future<SpeedNetworkingMatchModel> getNextMatch(String eventId);
  Future<void> leaveEvent(String eventId);
  Future<SpeedNetworkingSummaryModel> getSummary(String eventId);
  Future<List<Map<String, dynamic>>> getHistory({int page = 1, int perPage = 15});
}

class SpeedNetworkingRemoteDataSourceImpl
    implements SpeedNetworkingRemoteDataSource {
  final DioClient dioClient;

  static const String _knownEventsCacheKey = 'cached_sn_known_events_v1';
  static const String _historyCacheKey = 'cached_sn_history_v1';

  SpeedNetworkingRemoteDataSourceImpl(this.dioClient);

  CacheStore get _cache => dioClient.cacheStore ?? HiveCacheStore();

  Future<void> _saveKnownEventMeta(SpeedNetworkingEventModel event) async {
    if (event.id.isEmpty) return;
    try {
      final raw = await _cache.get<dynamic>(
        AppCacheBoxes.appCacheBox,
        _knownEventsCacheKey,
      );
      final map = <String, Map<String, dynamic>>{};
      if (raw is Map) {
        for (final entry in raw.entries) {
          if (entry.value is Map) {
            map[entry.key.toString()] =
                Map<String, dynamic>.from(entry.value as Map);
          }
        }
      }
      map[event.id] = {
        'id': event.id,
        'event_id': event.id,
        'title': event.title.isNotEmpty
            ? event.title
            : 'Speed Networking Session',
        'scheduled_start_time': event.scheduledStartTime,
        'actual_start_time': event.actualStartTime,
        'scheduled_end_time': event.scheduledEndTime,
        'total_rounds': event.totalRounds,
        'status': event.status,
      };
      await _cache.set(AppCacheBoxes.appCacheBox, _knownEventsCacheKey, map);
    } catch (_) {}
  }

  Future<Map<String, Map<String, dynamic>>> _getKnownEventsMeta() async {
    final map = <String, Map<String, dynamic>>{};
    try {
      final raw = await _cache.get<dynamic>(
        AppCacheBoxes.appCacheBox,
        _knownEventsCacheKey,
      );
      if (raw is Map) {
        for (final entry in raw.entries) {
          if (entry.value is Map) {
            map[entry.key.toString()] =
                Map<String, dynamic>.from(entry.value as Map);
          }
        }
      }
    } catch (_) {}
    return map;
  }

  Future<List<Map<String, dynamic>>> _getCachedHistory() async {
    try {
      final raw = await _cache.get<dynamic>(
        AppCacheBoxes.appCacheBox,
        _historyCacheKey,
      );
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _saveCachedHistory(List<Map<String, dynamic>> items) async {
    try {
      await _cache.set(AppCacheBoxes.appCacheBox, _historyCacheKey, items);
    } catch (_) {}
  }

  Future<void> _upsertSessionHistoryFromMatch(
    String eventId,
    SpeedNetworkingMatchModel match,
  ) async {
    if (eventId.isEmpty) return;
    final peers = <String, PeerProfileModel>{};
    for (final p in match.interactedPeers) {
      if (p.id.isNotEmpty) peers[p.id] = p;
    }
    if (match.peer != null && match.peer!.id.isNotEmpty) {
      peers[match.peer!.id] = match.peer!;
    }
    if (peers.isEmpty && !match.completed && !match.hasMetAllPeers) {
      return;
    }

    try {
      final knownMeta = await _getKnownEventsMeta();
      final meta = knownMeta[eventId] ?? <String, dynamic>{};
      final existingList = await _getCachedHistory();
      final existingIdx = existingList.indexWhere(
        (e) =>
            (e['event_id']?.toString() ?? e['id']?.toString() ?? '') == eventId,
      );

      final mergedPeers = <String, Map<String, dynamic>>{};
      if (existingIdx >= 0) {
        final prev = existingList[existingIdx];
        final prevSummary = prev['summary'] is Map ? prev['summary'] as Map : null;
        final prevPeers = prevSummary?['interacted_peers'] ?? prev['interacted_peers'];
        if (prevPeers is List) {
          for (final item in prevPeers) {
            if (item is Map) {
              final m = Map<String, dynamic>.from(item);
              final pid = m['id']?.toString() ?? '';
              if (pid.isNotEmpty) mergedPeers[pid] = m;
            }
          }
        }
      }
      for (final p in peers.values) {
        mergedPeers[p.id] = p.toJson();
      }

      final peersJsonList = mergedPeers.values.toList();
      final roundsCompleted = peersJsonList.isNotEmpty
          ? peersJsonList.length
          : (match.currentRound > 0 ? match.currentRound : 1);
      final nowIso = DateTime.now().toIso8601String();
      final title = match.title.isNotEmpty
          ? match.title
          : (meta['title']?.toString() ?? 'Speed Networking Session');
      final startTime = meta['actual_start_time']?.toString().isNotEmpty == true
          ? meta['actual_start_time'].toString()
          : (meta['scheduled_start_time']?.toString().isNotEmpty == true
              ? meta['scheduled_start_time'].toString()
              : nowIso);

      final record = <String, dynamic>{
        'id': eventId,
        'event_id': eventId,
        'title': title,
        'actual_start_time': startTime,
        'scheduled_start_time': meta['scheduled_start_time']?.toString() ?? startTime,
        'rounds_completed': roundsCompleted,
        'total_rounds': match.totalRounds,
        'peers_met_count': peersJsonList.length,
        'total_interactions_count': peersJsonList.length,
        'interacted_peers': peersJsonList,
        'summary': {
          'completed': match.completed,
          'has_met_all_peers': match.hasMetAllPeers,
          'message': match.message,
          'total_rounds': match.totalRounds,
          'rounds_completed': roundsCompleted,
          'total_interactions_count': peersJsonList.length,
          'interacted_peers': peersJsonList,
        },
      };

      if (existingIdx >= 0) {
        existingList[existingIdx] = record;
      } else {
        existingList.insert(0, record);
      }
      await _saveCachedHistory(existingList);
    } catch (_) {}
  }

  Future<void> _upsertSessionHistoryFromSummary(
    String eventId,
    SpeedNetworkingSummaryModel summary,
  ) async {
    if (eventId.isEmpty) return;
    if (summary.interactedPeers.isEmpty &&
        summary.roundsCompleted <= 0 &&
        summary.totalInteractionsCount <= 0 &&
        !summary.completed) {
      return;
    }

    try {
      final knownMeta = await _getKnownEventsMeta();
      final meta = knownMeta[eventId] ?? <String, dynamic>{};
      final existingList = await _getCachedHistory();
      final existingIdx = existingList.indexWhere(
        (e) =>
            (e['event_id']?.toString() ?? e['id']?.toString() ?? '') == eventId,
      );

      final mergedPeers = <String, Map<String, dynamic>>{};
      if (existingIdx >= 0) {
        final prev = existingList[existingIdx];
        final prevSummary = prev['summary'] is Map ? prev['summary'] as Map : null;
        final prevPeers = prevSummary?['interacted_peers'] ?? prev['interacted_peers'];
        if (prevPeers is List) {
          for (final item in prevPeers) {
            if (item is Map) {
              final m = Map<String, dynamic>.from(item);
              final pid = m['id']?.toString() ?? '';
              if (pid.isNotEmpty) mergedPeers[pid] = m;
            }
          }
        }
      }
      for (final p in summary.interactedPeers) {
        if (p.id.isNotEmpty) {
          mergedPeers[p.id] = p.toJson();
        }
      }

      final peersJsonList = mergedPeers.values.toList();
      final roundsCompleted = summary.roundsCompleted > 0
          ? summary.roundsCompleted
          : (peersJsonList.isNotEmpty ? peersJsonList.length : 1);
      final nowIso = DateTime.now().toIso8601String();
      final prevItem = existingIdx >= 0 ? existingList[existingIdx] : null;
      final title = meta['title']?.toString().isNotEmpty == true
          ? meta['title'].toString()
          : (prevItem?['title']?.toString().isNotEmpty == true
              ? prevItem!['title'].toString()
              : 'Speed Networking Session');
      final startTime = meta['actual_start_time']?.toString().isNotEmpty == true
          ? meta['actual_start_time'].toString()
          : (meta['scheduled_start_time']?.toString().isNotEmpty == true
              ? meta['scheduled_start_time'].toString()
              : (prevItem?['actual_start_time']?.toString().isNotEmpty == true
                  ? prevItem!['actual_start_time'].toString()
                  : nowIso));

      final record = <String, dynamic>{
        'id': eventId,
        'event_id': eventId,
        'title': title,
        'actual_start_time': startTime,
        'scheduled_start_time':
            meta['scheduled_start_time']?.toString() ?? startTime,
        'rounds_completed': roundsCompleted,
        'total_rounds': summary.totalRounds,
        'peers_met_count': peersJsonList.isNotEmpty
            ? peersJsonList.length
            : summary.totalInteractionsCount,
        'total_interactions_count': summary.totalInteractionsCount > 0
            ? summary.totalInteractionsCount
            : peersJsonList.length,
        'interacted_peers': peersJsonList,
        'summary': {
          'completed': summary.completed,
          'has_met_all_peers': summary.hasMetAllPeers,
          'message': summary.message,
          'total_rounds': summary.totalRounds,
          'rounds_completed': roundsCompleted,
          'total_interactions_count': summary.totalInteractionsCount > 0
              ? summary.totalInteractionsCount
              : peersJsonList.length,
          'interacted_peers': peersJsonList,
        },
      };

      if (existingIdx >= 0) {
        existingList[existingIdx] = record;
      } else {
        existingList.insert(0, record);
      }
      await _saveCachedHistory(existingList);
    } catch (_) {}
  }

  @override
  Future<SpeedNetworkingEventModel?> getActiveEvent() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingActiveEvent,
      queryParameters: {
        '_t': DateTime.now().millisecondsSinceEpoch,
      },
      options: Options(
        headers: const {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
        },
      ),
    );

    if (response.data != null && response.data is Map<String, dynamic>) {
      final json = response.data as Map<String, dynamic>;
      final rawData = json['data'];
      if (rawData != null && rawData is Map<String, dynamic>) {
        final model = SpeedNetworkingEventModel.fromJson(rawData);
        await _saveKnownEventMeta(model);
        return model;
      }
    }
    return null;
  }

  @override
  Future<SpeedNetworkingEventModel?> getEventDetails(String eventId) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingEventDetails(eventId),
      queryParameters: {
        '_t': DateTime.now().millisecondsSinceEpoch,
      },
    );

    if (response.data != null && response.data is Map<String, dynamic>) {
      final json = response.data as Map<String, dynamic>;
      final rawData = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;
      final model = SpeedNetworkingEventModel.fromJson(rawData);
      await _saveKnownEventMeta(model);
      return model;
    }
    return null;
  }

  @override
  Future<SpeedNetworkingMatchModel> joinEvent(String eventId) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.speedNetworkingJoin(eventId),
      );

      final json = response.data as Map<String, dynamic>;
      final rawData = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;

      if (json['status'] != null && rawData['status'] == null) {
        rawData['status'] = json['status'];
      }
      if (json['requires_payment'] != null &&
          rawData['requires_payment'] == null) {
        rawData['requires_payment'] = json['requires_payment'];
      }
      if (json['message'] != null && rawData['message'] == null) {
        rawData['message'] = json['message'];
      }

      final match = SpeedNetworkingMatchModel.fromJson(rawData);
      await _upsertSessionHistoryFromMatch(eventId, match);
      return match;
    } on DioException catch (e) {
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        final json = e.response!.data as Map<String, dynamic>;
        return SpeedNetworkingMatchModel.fromJson(json);
      }
      rethrow;
    }
  }

  @override
  Future<bool> verifyPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingVerifyPayment(eventId),
      data: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
    );

    if (response.data != null && response.data is Map<String, dynamic>) {
      final json = response.data as Map<String, dynamic>;
      final isSuccess = json['success'] == true || json['status'] == 'success';
      final data = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null;
      final isPaid = data?['is_paid'] == true ||
          data?['payment_status'] == 'paid' ||
          data?['can_join'] == true;
      return isSuccess && (isPaid || data == null);
    }
    return false;
  }

  @override
  Future<Map<String, dynamic>> registerEvent(String eventId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingRegister(eventId),
    );
    if (response.data is Map<String, dynamic>) {
      return response.data as Map<String, dynamic>;
    }
    return {};
  }

  @override
  Future<SpeedNetworkingHeartbeatModel> sendHeartbeat(
    String eventId, {
    String? userStatus,
    int? breakRemainingSeconds,
  }) async {
    final body = <String, dynamic>{};
    if (userStatus != null && userStatus.isNotEmpty) {
      body['user_status'] = userStatus;
    }
    if (breakRemainingSeconds != null) {
      body['break_remaining_seconds'] = breakRemainingSeconds;
    }

    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingHeartbeat(eventId),
      data: body.isNotEmpty ? body : null,
    );

    final json = response.data as Map<String, dynamic>;
    final hb = SpeedNetworkingHeartbeatModel.fromJson(json);
    if (hb.match != null) {
      await _upsertSessionHistoryFromMatch(eventId, hb.match!);
    }
    return hb;
  }

  @override
  Future<SpeedNetworkingMatchModel> getNextMatch(String eventId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingNextMatch(eventId),
    );

    final json = response.data as Map<String, dynamic>;
    final rawData = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final match = SpeedNetworkingMatchModel.fromJson(rawData);
    await _upsertSessionHistoryFromMatch(eventId, match);
    return match;
  }

  @override
  Future<void> leaveEvent(String eventId) async {
    await dioClient.dio.post(
      ApiEndpoints.speedNetworkingLeave(eventId),
    );
  }

  @override
  Future<SpeedNetworkingSummaryModel> getSummary(String eventId) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingSummary(eventId),
    );

    final json = response.data as Map<String, dynamic>;
    final summary = SpeedNetworkingSummaryModel.fromJson(json);
    await _upsertSessionHistoryFromSummary(eventId, summary);
    return summary;
  }

  List<Map<String, dynamic>> _extractHistoryListFromResponse(dynamic rawBody) {
    if (rawBody == null) return [];
    if (rawBody is List) {
      return rawBody
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (rawBody is Map) {
      final json = Map<String, dynamic>.from(rawBody);
      final data = json['data'];
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      if (data is Map) {
        final dataMap = Map<String, dynamic>.from(data);
        final nestedCandidates = [
          dataMap['data'],
          dataMap['history'],
          dataMap['events'],
          dataMap['sessions'],
          dataMap['items'],
          dataMap['records'],
          dataMap['past_events'],
        ];
        for (final candidate in nestedCandidates) {
          if (candidate is List) {
            return candidate
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          }
        }
      }
      final topCandidates = [
        json['history'],
        json['events'],
        json['sessions'],
        json['items'],
        json['records'],
      ];
      for (final candidate in topCandidates) {
        if (candidate is List) {
          return candidate
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    }
    return [];
  }

  @override
  Future<List<Map<String, dynamic>>> getHistory({
    int page = 1,
    int perPage = 15,
  }) async {
    List<Map<String, dynamic>> apiItems = [];
    final candidateEndpoints = <String>[
      ApiEndpoints.speedNetworkingHistory,
      '/speed-networking/my-history',
      '/speed-networking/events/history',
    ];

    for (final endpoint in candidateEndpoints) {
      try {
        final response = await dioClient.dio.get(
          endpoint,
          queryParameters: {
            'page': page,
            'per_page': perPage,
          },
        );
        final parsed = _extractHistoryListFromResponse(response.data);
        if (parsed.isNotEmpty) {
          apiItems = parsed;
          break;
        }
        // If primary endpoint succeeded with 200 and valid empty list, no need to hit fallbacks
        if (response.statusCode == 200) {
          break;
        }
      } catch (_) {
        // Continue to next candidate endpoint or local/summary fallback
      }
    }

    // Discover active/recent speed networking event and sync its summary if participated
    try {
      final activeEvent = await getActiveEvent();
      if (activeEvent != null && activeEvent.id.isNotEmpty) {
        try {
          await getSummary(activeEvent.id);
        } catch (_) {}
      }
    } catch (_) {}

    // If API history endpoint was unavailable/empty, also discover speed_networking events from /events/all
    if (apiItems.isEmpty) {
      try {
        final evResp = await dioClient.dio.get(ApiEndpoints.eventsAll);
        if (evResp.data is Map) {
          final evData = (evResp.data as Map)['data'];
          final rawEvents = <Map<String, dynamic>>[];
          if (evData is List) {
            for (final item in evData.whereType<Map>()) {
              rawEvents.add(Map<String, dynamic>.from(item));
            }
          } else if (evData is Map) {
            for (final key in [
              'past_events',
              'today_events',
              'live_events',
              'upcoming_events',
              'events',
              'items',
              'data',
            ]) {
              final list = evData[key];
              if (list is List) {
                for (final item in list.whereType<Map>()) {
                  rawEvents.add(Map<String, dynamic>.from(item));
                }
              }
            }
          }
          for (final ev in rawEvents) {
            final type =
                (ev['event_type'] ?? ev['event_category'] ?? ev['type'] ?? '')
                    .toString()
                    .toLowerCase();
            if (type.contains('speed_networking') ||
                type.contains('speed-networking')) {
              final model = SpeedNetworkingEventModel.fromJson(ev);
              if (model.id.isNotEmpty) {
                await _saveKnownEventMeta(model);
              }
            }
          }
        }
      } catch (_) {}
    }

    // Also check any known events in cache and refresh their summary if needed
    try {
      final knownMeta = await _getKnownEventsMeta();
      for (final eventId in knownMeta.keys.take(10)) {
        final alreadyInApi = apiItems.any(
          (e) =>
              (e['event_id']?.toString() ??
                  e['id']?.toString() ??
                  (e['event'] is Map ? e['event']['id']?.toString() : '') ??
                  '') ==
              eventId,
        );
        if (!alreadyInApi) {
          try {
            await getSummary(eventId);
          } catch (_) {}
        }
      }
    } catch (_) {}

    final cachedItems = await _getCachedHistory();
    final mergedById = <String, Map<String, dynamic>>{};

    for (final item in apiItems) {
      final eventSub = item['event'] is Map ? item['event'] as Map : null;
      final id = (item['event_id'] ??
              item['id'] ??
              item['_id'] ??
              eventSub?['id'] ??
              eventSub?['event_id'])
          ?.toString() ??
          '';
      if (id.isNotEmpty) {
        mergedById[id] = item;
      } else {
        mergedById['api_${mergedById.length}'] = item;
      }
    }

    for (final cached in cachedItems) {
      final id =
          (cached['event_id'] ?? cached['id'] ?? cached['_id'])?.toString() ??
              '';
      if (id.isEmpty) continue;
      if (!mergedById.containsKey(id)) {
        mergedById[id] = cached;
      } else {
        // Enrich API item with cached peers if API list item omitted interacted_peers
        final existing = mergedById[id]!;
        final existingSummary = existing['summary'] is Map
            ? Map<String, dynamic>.from(existing['summary'] as Map)
            : <String, dynamic>{};
        final existingPeers = existingSummary['interacted_peers'] ??
            existing['interacted_peers'];
        if (existingPeers is! List || existingPeers.isEmpty) {
          final cachedSummary = cached['summary'] is Map
              ? Map<String, dynamic>.from(cached['summary'] as Map)
              : <String, dynamic>{};
          final cachedPeers =
              cachedSummary['interacted_peers'] ?? cached['interacted_peers'];
          if (cachedPeers is List && cachedPeers.isNotEmpty) {
            existing['interacted_peers'] = cachedPeers;
            existingSummary['interacted_peers'] = cachedPeers;
            existing['summary'] = existingSummary;
          }
        }
      }
    }

    final result = mergedById.values.toList();
    if (result.isNotEmpty) {
      await _saveCachedHistory(result);
    }
    return result;
  }
}
