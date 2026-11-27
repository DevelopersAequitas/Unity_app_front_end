import '../../../highlights/domain/entities/introduced_peer_entity.dart';
import '../../../home/domain/entities/timeline_item_entity.dart';
import '../../../milestones/domain/entities/milestone_entity.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../entities/bookmarked_peers_result.dart';
import '../entities/geo_peer_entity.dart';
import '../entities/match_peer_entity.dart';
import '../entities/peer_entity.dart';
import '../entities/peer_request_entity.dart';

abstract class PeersRepository {
  Future<List<PeerEntity>> getAllPeers({
    int page = 1,
    int limit = 20,
    String? search,
    String? sort,
  });

  Future<List<PeerEntity>> getCachedAllPeers();

  Future<List<PeerEntity>> getMyConnections({
    int page = 1,
    int limit = 20,
    String? search,
  });

  Future<List<PeerEntity>> getCachedMyConnections();

  Future<List<PeerRequestEntity>> getConnectionRequests({
    int page = 1,
    int limit = 20,
  });

  Future<List<PeerRequestEntity>> getCachedConnectionRequests();

  Future<List<PeerRequestEntity>> getSentConnectionRequests({
    int page = 1,
    int limit = 20,
  });

  Future<List<PeerRequestEntity>> getCachedSentConnectionRequests();

  Future<List<GeoPeerEntity>> getNearbyPeers({
    int page = 1,
    int limit = 20,
    double? radiusKm,
    double? latitude,
    double? longitude,
  });

  Future<List<GeoPeerEntity>> getCachedNearbyPeers();

  Future<List<MatchPeerEntity>> getMatchPeers();

  Future<List<MatchPeerEntity>> getCachedMatches();

  Future<ProfileEntity> getMemberProfile(String memberId);

  Future<List<TimelineItemEntity>> getMemberPosts(String memberId, {int page = 1});

  Future<void> followUser(String userId);

  Future<void> unfollowUser(String userId);

  Future<void> sendConnectionRequest(String memberId);

  Future<void> acceptConnectionRequest(String requesterId);

  Future<void> declineConnectionRequest(String memberId);

  Future<void> removeConnection(String memberId);

  Future<void> cancelSentConnectionRequest(String requestId);

  Future<void> togglePeerBookmark(String memberId, bool isCurrentlyBookmarked);

  Future<BookmarkedPeersResult> getBookmarkedPeers({int page = 1, int limit = 15});

  Future<List<PeerEntity>> getCachedBookmarkedPeers();

  Future<List<IntroducedPeerEntity>> getMemberIntroducedPeers(String memberId);

  Future<List<BadgeDetailEntity>> getPeerBadges(String peerId);

  Future<bool> blockPeer(String peerId, {String reason = 'Spam messages'});

  Future<bool> unblockPeer(String peerId);

  Future<List<Map<String, dynamic>>> getBlockedPeers();

  Future<bool> getPeerBlockStatus(String peerId);

  Future<String> getPeerNote(String peerId);

  Future<void> savePeerNote(String peerId, String note);
}
