import '../entities/speed_networking_match_entity.dart';
import '../repositories/speed_networking_repository.dart';

class JoinSpeedNetworkingUseCase {
  final SpeedNetworkingRepository repository;

  JoinSpeedNetworkingUseCase(this.repository);

  Future<SpeedNetworkingMatchEntity> call(String eventId) {
    return repository.joinEvent(eventId);
  }
}
