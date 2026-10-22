import '../entities/speed_networking_match_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetNextSpeedNetworkingMatchUseCase {
  final SpeedNetworkingRepository repository;

  GetNextSpeedNetworkingMatchUseCase(this.repository);

  Future<SpeedNetworkingMatchEntity> call(String eventId) {
    return repository.getNextMatch(eventId);
  }
}
