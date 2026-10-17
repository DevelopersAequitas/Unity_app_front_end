import '../entities/speed_networking_event_details_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetActiveSpeedNetworkingEventUseCase {
  final SpeedNetworkingRepository _repository;

  const GetActiveSpeedNetworkingEventUseCase(this._repository);

  Future<SpeedNetworkingEventDetailsEntity?> call() {
    return _repository.getActiveEvent();
  }
}
