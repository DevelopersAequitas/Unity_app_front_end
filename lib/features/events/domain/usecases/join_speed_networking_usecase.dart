import '../entities/speed_networking_match_entity.dart';
import '../repositories/speed_networking_repository.dart';

class JoinSpeedNetworkingUseCase {
  final SpeedNetworkingRepository _repository;

  JoinSpeedNetworkingUseCase(this._repository);

  Future<SpeedNetworkingMatchEntity?> call({required String eventId}) {
    return _repository.joinEvent(eventId: eventId);
  }
}
