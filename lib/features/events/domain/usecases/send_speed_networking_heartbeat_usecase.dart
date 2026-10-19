import '../entities/speed_networking_match_entity.dart';
import '../repositories/speed_networking_repository.dart';

class SendSpeedNetworkingHeartbeatUseCase {
  final SpeedNetworkingRepository repository;

  SendSpeedNetworkingHeartbeatUseCase(this.repository);

  Future<SpeedNetworkingMatchEntity?> call({required String eventId}) {
    return repository.sendHeartbeat(eventId: eventId);
  }
}
