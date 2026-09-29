import 'peer_entity.dart';

class BookmarkedPeersResult {
  final List<PeerEntity> peers;
  final int total;
  final int currentPage;
  final int lastPage;

  const BookmarkedPeersResult({
    required this.peers,
    required this.total,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  bool get hasMore => currentPage < lastPage;
}
