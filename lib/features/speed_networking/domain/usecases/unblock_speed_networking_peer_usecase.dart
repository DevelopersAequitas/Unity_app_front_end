import '../repositories/speed_networking_repository.dart';

class UnblockSpeedNetworkingPeerUseCase {
  final SpeedNetworkingRepository repository;

  UnblockSpeedNetworkingPeerUseCase(this.repository);

  Future<void> call(String peerId) {
    return repository.unblockPeer(peerId);
  }
}
