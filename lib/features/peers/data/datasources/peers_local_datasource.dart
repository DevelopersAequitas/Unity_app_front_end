import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/cache_store.dart';
import '../models/match_peer_model.dart';
import '../models/peer_model.dart';
import '../models/peer_request_model.dart';

abstract class PeersLocalDataSource {
  Future<void> cacheAllPeers(List<Map<String, dynamic>> list);
  Future<List<PeerModel>> getCachedAllPeers();
  Future<void> cacheMyConnections(List<Map<String, dynamic>> list);
  Future<List<PeerModel>> getCachedMyConnections();
  Future<void> cacheConnectionRequests(List<Map<String, dynamic>> list);
  Future<List<PeerRequestModel>> getCachedConnectionRequests();
  Future<void> cacheSentConnectionRequests(List<Map<String, dynamic>> list);
  Future<List<PeerRequestModel>> getCachedSentConnectionRequests();
  Future<void> cacheMatches(List<Map<String, dynamic>> list);
  Future<List<MatchPeerModel>> getCachedMatches();
  Future<void> cacheNearbyPeers(List<Map<String, dynamic>> list);
  Future<List<PeerModel>> getCachedNearbyPeers();
  Future<void> cacheBookmarkedPeers(List<Map<String, dynamic>> list);
  Future<List<PeerModel>> getCachedBookmarkedPeers();
  Future<String?> getCachedPeerNote(String peerId);
  Future<void> cachePeerNote(String peerId, String note);
}

class PeersLocalDataSourceImpl implements PeersLocalDataSource {
  static const String _peerNotesCacheKey = 'peer_private_notes_v1';
  static const String _speedNetworkingNotesCacheKey =
      'speed_networking_meeting_notes_v1';

  final CacheStore cacheStore;

  PeersLocalDataSourceImpl({required this.cacheStore});

  @override
  Future<void> cacheAllPeers(List<Map<String, dynamic>> list) async {
    await cacheStore.set(AppCacheBoxes.peersBox, AppCacheKeys.allPeers, list);
  }

  @override
  Future<List<PeerModel>> getCachedAllPeers() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.allPeers,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheMyConnections(List<Map<String, dynamic>> list) async {
    await cacheStore.set(
      AppCacheBoxes.peersBox,
      AppCacheKeys.myConnections,
      list,
    );
  }

  @override
  Future<List<PeerModel>> getCachedMyConnections() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.myConnections,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheConnectionRequests(List<Map<String, dynamic>> list) async {
    await cacheStore.set(
      AppCacheBoxes.peersBox,
      AppCacheKeys.connectionRequests,
      list,
    );
  }

  @override
  Future<List<PeerRequestModel>> getCachedConnectionRequests() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.connectionRequests,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerRequestModel.fromJson(e, isSent: false))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheSentConnectionRequests(List<Map<String, dynamic>> list) async {
    await cacheStore.set(
      AppCacheBoxes.peersBox,
      AppCacheKeys.sentConnectionRequests,
      list,
    );
  }

  @override
  Future<List<PeerRequestModel>> getCachedSentConnectionRequests() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.sentConnectionRequests,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerRequestModel.fromJson(e, isSent: true))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheMatches(List<Map<String, dynamic>> list) async {
    await cacheStore.set(AppCacheBoxes.peersBox, AppCacheKeys.matchPeers, list);
  }

  @override
  Future<List<MatchPeerModel>> getCachedMatches() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.matchPeers,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerModel.fromJson(e))
          .map(
            (p) => MatchPeerModel(
              peer: p,
              matchPercentage: 85 + (p.id.hashCode.abs() % 14),
              matchReasons: [
                if (p.category != null) 'Shared Domain Focus: ${p.category}',
                if (p.city != null) 'Based in ${p.city}',
              ],
            ),
          )
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheNearbyPeers(List<Map<String, dynamic>> list) async {
    await cacheStore.set(AppCacheBoxes.peersBox, AppCacheKeys.nearbyPeers, list);
  }

  @override
  Future<List<PeerModel>> getCachedNearbyPeers() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.nearbyPeers,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheBookmarkedPeers(List<Map<String, dynamic>> list) async {
    await cacheStore.set(AppCacheBoxes.peersBox, AppCacheKeys.bookmarkedPeers, list);
  }

  @override
  Future<List<PeerModel>> getCachedBookmarkedPeers() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.peersBox,
      AppCacheKeys.bookmarkedPeers,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => PeerModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<String?> getCachedPeerNote(String peerId) async {
    final cleanId = peerId.trim();
    if (cleanId.isEmpty) return null;
    try {
      final rawNotes = await cacheStore.get<dynamic>(
        AppCacheBoxes.appCacheBox,
        _peerNotesCacheKey,
      );
      if (rawNotes is Map && rawNotes.containsKey(cleanId)) {
        return rawNotes[cleanId]?.toString() ?? '';
      }
    } catch (_) {}

    // Seamless fallback to notes saved during a Speed Collaboration session.
    try {
      final rawSpeedNotes = await cacheStore.get<dynamic>(
        AppCacheBoxes.appCacheBox,
        _speedNetworkingNotesCacheKey,
      );
      if (rawSpeedNotes is Map && rawSpeedNotes[cleanId] != null) {
        final fallback = rawSpeedNotes[cleanId].toString().trim();
        if (fallback.isNotEmpty) return fallback;
      }
    } catch (_) {}

    return null;
  }

  @override
  Future<void> cachePeerNote(String peerId, String note) async {
    final cleanId = peerId.trim();
    if (cleanId.isEmpty) return;
    final cleanNote = note.trim();
    try {
      final rawNotes = await cacheStore.get<dynamic>(
        AppCacheBoxes.appCacheBox,
        _peerNotesCacheKey,
      );
      final map = rawNotes is Map
          ? Map<String, dynamic>.from(rawNotes)
          : <String, dynamic>{};
      if (cleanNote.isEmpty) {
        map.remove(cleanId);
      } else {
        map[cleanId] = cleanNote;
      }
      await cacheStore.set(AppCacheBoxes.appCacheBox, _peerNotesCacheKey, map);
    } catch (_) {}
  }
}

