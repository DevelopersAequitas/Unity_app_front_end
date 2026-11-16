import '../entities/peer_profile_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetSpeedNetworkingBlockedPeersUseCase {
  final SpeedNetworkingRepository repository;

  GetSpeedNetworkingBlockedPeersUseCase(this.repository);

  Future<List<PeerProfileEntity>> call() {
    return repository.getBlockedPeers();
  }
}
