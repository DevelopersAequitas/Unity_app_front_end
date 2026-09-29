import '../../domain/entities/bookmarked_peers_result.dart';
import 'peer_model.dart';

class BookmarkedPeersModelResult {
  final List<PeerModel> peers;
  final int total;
  final int currentPage;
  final int lastPage;

  const BookmarkedPeersModelResult({
    required this.peers,
    required this.total,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  BookmarkedPeersResult toEntity() {
    return BookmarkedPeersResult(
      peers: peers.map((p) => p.toEntity()).toList(),
      total: total,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }
}
