import '../entities/speed_networking_match_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetNextSpeedNetworkingMatchUseCase {
  final SpeedNetworkingRepository _repository;

  GetNextSpeedNetworkingMatchUseCase(this._repository);

  Future<SpeedNetworkingMatchEntity?> call({required String eventId}) {
    return _repository.getNextMatch(eventId: eventId);
  }
}
