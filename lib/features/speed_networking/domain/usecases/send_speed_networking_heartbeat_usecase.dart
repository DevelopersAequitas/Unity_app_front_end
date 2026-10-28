import '../entities/speed_networking_heartbeat_entity.dart';
import '../repositories/speed_networking_repository.dart';

class SendSpeedNetworkingHeartbeatUseCase {
  final SpeedNetworkingRepository repository;

  SendSpeedNetworkingHeartbeatUseCase(this.repository);

  Future<SpeedNetworkingHeartbeatEntity> call(
    String eventId, {
    String? userStatus,
    int? breakRemainingSeconds,
  }) {
    return repository.sendHeartbeat(
      eventId,
      userStatus: userStatus,
      breakRemainingSeconds: breakRemainingSeconds,
    );
  }
}
