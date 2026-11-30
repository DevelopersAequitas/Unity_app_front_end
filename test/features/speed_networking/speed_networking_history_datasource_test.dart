import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/core/cache/app_cache_keys.dart';
import 'package:unity_app/core/cache/cache_store.dart';
import 'package:unity_app/core/network/api_exception.dart';
import 'package:unity_app/core/network/dio_client.dart';
import 'package:unity_app/features/speed_networking/data/datasources/speed_networking_remote_datasource.dart';

const _historyKey = 'cached_sn_history_v1';

class _MemCache implements CacheStore {
  final Map<String, Map<String, dynamic>> boxes = {};
  @override
  Future<void> clear(String b) async => boxes.remove(b);
  @override
  Future<void> delete(String b, String k) async => boxes[b]?.remove(k);
  @override
  Future<T?> get<T>(String b, String k) async => boxes[b]?[k] as T?;
  @override
  Future<Map<String, dynamic>> getAll(String b) async => Map.of(boxes[b] ?? {});
  @override
  Future<bool> has(String b, String k) async => boxes[b]?.containsKey(k) ?? false;
  @override
  Future<void> init() async {}
  @override
  Future<void> set(String b, String k, dynamic v) async =>
      boxes.putIfAbsent(b, () => {})[k] = v;
  @override
  Future<void> setWithExpiry(String b, String k, dynamic v, {required Duration ttl}) =>
      set(b, k, v);
}

/// Server knows only `ev_new`; `ev_deleted` was deleted on the server.
class _Server implements HttpClientAdapter {
  final List<String> paths = [];
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    paths.add(o.path);
    var status = 200;
    Object body = {'status': 'success', 'data': {}};
    if (o.path.endsWith('/history')) {
      body = {
        'status': 'success',
        'data': [
          {
            'event_id': 'ev_new',
            'title': 'New',
            'scheduled_start_time': '2026-11-29T10:00:00Z',
            'summary': {'peers_met_count': 1},
          },
        ],
      };
    } else if (o.path.contains('ev_deleted')) {
      status = 404;
      body = {'status': 'error', 'message': 'Speed Collaboration event not found.'};
    }
    return ResponseBody.fromString(jsonEncode(body), status,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }
}

Map<String, dynamic> _cached(String id, String date) => {
      'event_id': id,
      'title': id,
      'scheduled_start_time': date,
      'peers_met_count': 2,
      'summary': {'peers_met_count': 2},
    };

void main() {
  late _MemCache cache;
  late _Server server;
  late SpeedNetworkingRemoteDataSourceImpl ds;

  setUp(() {
    cache = _MemCache();
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    final client = DioClient(cacheStore: cache, customDio: dio);
    // After DioClient: its constructor installs its own adapter.
    dio.httpClientAdapter = server;
    ds = SpeedNetworkingRemoteDataSourceImpl(client);
    cache.set(AppCacheBoxes.appCacheBox, _historyKey, [
      _cached('ev_old', '2026-11-20T10:00:00Z'),
      _cached('ev_deleted', '2026-11-25T10:00:00Z'),
    ]);
  });

  test('page 1 = server sessions + phone-only sessions, newest first, one request', () async {
    final page = await ds.getHistory(page: 1, perPage: 15);

    expect(page.items.map((e) => e['event_id']), ['ev_new', 'ev_deleted', 'ev_old']);
    expect(page.items.first['_local_only'], isNull);
    expect(page.items[1]['_local_only'], isTrue, reason: 'needs a server check');
    expect(server.paths.where((p) => p.contains('/summary')), isEmpty,
        reason: 'no per-event summary calls while loading the list');
    expect(server.paths.length, 1);

    final cached = await cache.get<List>(AppCacheBoxes.appCacheBox, _historyKey);
    expect(cached!.any((e) => (e as Map).containsKey('_local_only')), isFalse);
  });

  test('page 2+ never re-adds phone-only sessions', () async {
    final page = await ds.getHistory(page: 2, perPage: 15);
    expect(page.items.map((e) => e['event_id']), ['ev_new']);
  });

  test('summary 404 throws ApiException(404) and forgets the event locally', () async {
    await expectLater(
      ds.getSummary('ev_deleted'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
    );
    final cached = await cache.get<List>(AppCacheBoxes.appCacheBox, _historyKey);
    expect(cached!.map((e) => (e as Map)['event_id']), ['ev_old']);
  });
}
