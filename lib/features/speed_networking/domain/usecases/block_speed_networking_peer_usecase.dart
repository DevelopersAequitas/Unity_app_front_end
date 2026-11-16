import '../entities/peer_profile_entity.dart';
import '../repositories/speed_networking_repository.dart';

class BlockSpeedNetworkingPeerUseCase {
  final SpeedNetworkingRepository repository;

  BlockSpeedNetworkingPeerUseCase(this.repository);

  Future<void> call({
    required String peerId,
    String? eventId,
    String? reason,
    PeerProfileEntity? peerProfile,
  }) {
    return repository.blockPeer(
      peerId: peerId,
      eventId: eventId,
      reason: reason,
      peerProfile: peerProfile,
    );
  }
}
