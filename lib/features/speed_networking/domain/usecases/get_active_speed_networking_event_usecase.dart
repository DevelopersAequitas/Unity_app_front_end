import '../entities/speed_networking_event_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetActiveSpeedNetworkingEventUseCase {
  final SpeedNetworkingRepository repository;

  GetActiveSpeedNetworkingEventUseCase(this.repository);

  Future<SpeedNetworkingEventEntity?> call() {
    return repository.getActiveEvent();
  }
}
