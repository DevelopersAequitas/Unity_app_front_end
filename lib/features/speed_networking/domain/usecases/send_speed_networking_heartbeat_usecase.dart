import '../entities/speed_networking_heartbeat_entity.dart';
import '../repositories/speed_networking_repository.dart';

class SendSpeedNetworkingHeartbeatUseCase {
  final SpeedNetworkingRepository repository;

  SendSpeedNetworkingHeartbeatUseCase(this.repository);

  Future<SpeedNetworkingHeartbeatEntity> call(String eventId) {
    return repository.sendHeartbeat(eventId);
  }
}
