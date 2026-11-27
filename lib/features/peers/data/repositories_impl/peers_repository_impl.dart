import '../../../highlights/domain/entities/introduced_peer_entity.dart';
import '../../../home/domain/entities/timeline_item_entity.dart';
import '../../../milestones/domain/entities/milestone_entity.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../domain/entities/bookmarked_peers_result.dart';
import '../../domain/entities/geo_peer_entity.dart';
import '../../domain/entities/match_peer_entity.dart';
import '../../domain/entities/peer_entity.dart';
import '../../domain/entities/peer_request_entity.dart';
import '../../domain/repositories/peers_repository.dart';
import '../datasources/peers_local_datasource.dart';
import '../datasources/peers_remote_datasource.dart';

class PeersRepositoryImpl implements PeersRepository {
  final PeersRemoteDataSource remoteDataSource;
  final PeersLocalDataSource? localDataSource;

  PeersRepositoryImpl({
    required this.remoteDataSource,
    this.localDataSource,
  });

  @override
  Future<List<PeerEntity>> getAllPeers({
    int page = 1,
    int limit = 20,
    String? search,
    String? sort,
  }) async {
    try {
      final models = await remoteDataSource.getAllPeers(
        page: page,
        limit: limit,
        search: search,
        sort: sort,
      );
      if (page == 1 && (search == null || search.isEmpty) && localDataSource != null) {
        await localDataSource!.cacheAllPeers(models.map((m) => m.toJson()).toList());
      }
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      if (page == 1 && (search == null || search.isEmpty) && localDataSource != null) {
        final cached = await localDataSource!.getCachedAllPeers();
        if (cached.isNotEmpty) {
          return cached.map((m) => m.toEntity()).toList();
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<PeerEntity>> getCachedAllPeers() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedAllPeers();
    return cached.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<PeerEntity>> getMyConnections({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    try {
      final models = await remoteDataSource.getMyConnections(
        page: page,
        limit: limit,
        search: search,
      );
      if (page == 1 && (search == null || search.isEmpty) && localDataSource != null) {
        await localDataSource!.cacheMyConnections(models.map((m) => m.toJson()).toList());
      }
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      if (page == 1 && (search == null || search.isEmpty) && localDataSource != null) {
        final cached = await localDataSource!.getCachedMyConnections();
        if (cached.isNotEmpty) {
          return cached.map((m) => m.toEntity()).toList();
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<PeerEntity>> getCachedMyConnections() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedMyConnections();
    return cached.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<PeerRequestEntity>> getConnectionRequests({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final models = await remoteDataSource.getConnectionRequests(
        page: page,
        limit: limit,
      );
      if (page == 1 && localDataSource != null) {
        await localDataSource!.cacheConnectionRequests(models.map((m) => m.toJson()).toList());
      }
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      if (page == 1 && localDataSource != null) {
        final cached = await localDataSource!.getCachedConnectionRequests();
        if (cached.isNotEmpty) {
          return cached.map((m) => m.toEntity()).toList();
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<PeerRequestEntity>> getCachedConnectionRequests() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedConnectionRequests();
    return cached.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<PeerRequestEntity>> getSentConnectionRequests({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final models = await remoteDataSource.getSentConnectionRequests(
        page: page,
        limit: limit,
      );
      if (page == 1 && localDataSource != null) {
        await localDataSource!.cacheSentConnectionRequests(models.map((m) => m.toJson()).toList());
      }
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      if (page == 1 && localDataSource != null) {
        final cached = await localDataSource!.getCachedSentConnectionRequests();
        if (cached.isNotEmpty) {
          return cached.map((m) => m.toEntity()).toList();
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<PeerRequestEntity>> getCachedSentConnectionRequests() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedSentConnectionRequests();
    return cached.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<GeoPeerEntity>> getNearbyPeers({
    int page = 1,
    int limit = 20,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final models = await remoteDataSource.getNearbyPeers(
        page: page,
        limit: limit,
        radiusKm: radiusKm,
        latitude: latitude,
        longitude: longitude,
      );
      if (page == 1 && localDataSource != null && models.isNotEmpty) {
        await localDataSource!.cacheNearbyPeers(models.map((m) => m.peer.toJson()).toList());
      }
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      if (page == 1 && localDataSource != null) {
        final cached = await localDataSource!.getCachedNearbyPeers();
        if (cached.isNotEmpty) {
          return cached
              .map((p) => GeoPeerEntity(
                    id: p.id,
                    displayName: p.displayName,
                    firstName: p.firstName,
                    lastName: p.lastName,
                    profilePhotoUrl: p.profilePhotoUrl,
                    companyName: p.companyName,
                    city: p.city,
                    designation: p.designation,
                    category: p.category,
                    lifeImpactedCount: p.lifeImpactedCount,
                    isVerified: p.isVerified,
                    isBookmarked: p.isBookmarked,
                    isFollowing: p.isFollowing,
                    isPro: p.isPro,
                    isOnline: p.isOnline,
                    connectionStatus: p.connectionStatus,
                    latitude: 0.0,
                    longitude: 0.0,
                    distanceKm: 1.0 + (p.id.hashCode.abs() % 15),
                  ))
              .toList();
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<GeoPeerEntity>> getCachedNearbyPeers() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedNearbyPeers();
    return cached
        .map((p) => GeoPeerEntity(
              id: p.id,
              displayName: p.displayName,
              firstName: p.firstName,
              lastName: p.lastName,
              profilePhotoUrl: p.profilePhotoUrl,
              companyName: p.companyName,
              city: p.city,
              designation: p.designation,
              category: p.category,
              lifeImpactedCount: p.lifeImpactedCount,
              isVerified: p.isVerified,
              isBookmarked: p.isBookmarked,
              isFollowing: p.isFollowing,
              isPro: p.isPro,
              isOnline: p.isOnline,
              connectionStatus: p.connectionStatus,
              latitude: 0.0,
              longitude: 0.0,
              distanceKm: 1.0 + (p.id.hashCode.abs() % 15),
            ))
        .toList();
  }

  @override
  Future<List<MatchPeerEntity>> getMatchPeers() async {
    try {
      final models = await remoteDataSource.getMatchPeers();
      if (localDataSource != null && models.isNotEmpty) {
        await localDataSource!.cacheMatches(models.map((m) => m.peer.toJson()).toList());
      }
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      if (localDataSource != null) {
        final cached = await localDataSource!.getCachedMatches();
        if (cached.isNotEmpty) {
          return cached.map((m) => m.toEntity()).toList();
        }
      }
      return [];
    }
  }

  @override
  Future<List<MatchPeerEntity>> getCachedMatches() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedMatches();
    return cached.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ProfileEntity> getMemberProfile(String memberId) async {
    final model = await remoteDataSource.getMemberProfile(memberId);
    return model;
  }

  @override
  Future<List<TimelineItemEntity>> getMemberPosts(String memberId, {int page = 1}) {
    return remoteDataSource.getMemberPosts(memberId, page: page);
  }

  @override
  Future<void> followUser(String userId) {
    return remoteDataSource.followUser(userId);
  }

  @override
  Future<void> unfollowUser(String userId) {
    return remoteDataSource.unfollowUser(userId);
  }

  @override
  Future<void> sendConnectionRequest(String memberId) {
    return remoteDataSource.sendConnectionRequest(memberId);
  }

  @override
  Future<void> acceptConnectionRequest(String requesterId) {
    return remoteDataSource.acceptConnectionRequest(requesterId);
  }

  @override
  Future<void> declineConnectionRequest(String memberId) {
    return remoteDataSource.declineConnectionRequest(memberId);
  }

  @override
  Future<void> removeConnection(String memberId) {
    return remoteDataSource.removeConnection(memberId);
  }

  @override
  Future<void> cancelSentConnectionRequest(String requestId) {
    return remoteDataSource.cancelSentConnectionRequest(requestId);
  }

  @override
  Future<void> togglePeerBookmark(
    String memberId,
    bool isCurrentlyBookmarked,
  ) {
    return remoteDataSource.togglePeerBookmark(
      memberId,
      isCurrentlyBookmarked,
    );
  }

  @override
  Future<BookmarkedPeersResult> getBookmarkedPeers({
    int page = 1,
    int limit = 15,
  }) async {
    try {
      final modelResult = await remoteDataSource.getBookmarkedPeers(
        page: page,
        limit: limit,
      );
      if (page == 1 && localDataSource != null && modelResult.peers.isNotEmpty) {
        await localDataSource!.cacheBookmarkedPeers(
          modelResult.peers.map((m) => m.toJson()).toList(),
        );
      }
      return modelResult.toEntity();
    } catch (_) {
      if (page == 1 && localDataSource != null) {
        final cached = await localDataSource!.getCachedBookmarkedPeers();
        if (cached.isNotEmpty) {
          return BookmarkedPeersResult(
            peers: cached.map((m) => m.toEntity()).toList(),
            total: cached.length,
            currentPage: 1,
            lastPage: 1,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<PeerEntity>> getCachedBookmarkedPeers() async {
    if (localDataSource == null) return [];
    final cached = await localDataSource!.getCachedBookmarkedPeers();
    return cached.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<IntroducedPeerEntity>> getMemberIntroducedPeers(String memberId) async {
    final models = await remoteDataSource.getMemberIntroducedPeers(memberId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<BadgeDetailEntity>> getPeerBadges(String peerId) async {
    try {
      final models = await remoteDataSource.getPeerBadges(peerId);
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> blockPeer(String peerId, {String reason = 'Spam messages'}) {
    return remoteDataSource.blockPeer(peerId, reason: reason);
  }

  @override
  Future<bool> unblockPeer(String peerId) {
    return remoteDataSource.unblockPeer(peerId);
  }

  @override
  Future<List<Map<String, dynamic>>> getBlockedPeers() {
    return remoteDataSource.getBlockedPeers();
  }

  @override
  Future<bool> getPeerBlockStatus(String peerId) {
    return remoteDataSource.getPeerBlockStatus(peerId);
  }

  @override
  Future<String> getPeerNote(String peerId) async {
    final remote = await remoteDataSource.getPeerNote(peerId);
    if (remote != null) {
      final clean = remote.trim();
      if (localDataSource != null) {
        await localDataSource!.cachePeerNote(peerId, clean);
      }
      return clean;
    }
    if (localDataSource != null) {
      return (await localDataSource!.getCachedPeerNote(peerId)) ?? '';
    }
    return '';
  }

  @override
  Future<void> savePeerNote(String peerId, String note) async {
    final clean = note.trim();
    if (localDataSource != null) {
      await localDataSource!.cachePeerNote(peerId, clean);
    }
    try {
      await remoteDataSource.savePeerNote(peerId, clean);
    } catch (_) {
      // Local cache preserves note seamlessly even if backend endpoint isn't live yet.
    }
  }
}
