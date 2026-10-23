import '../entities/speed_networking_event_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetSpeedNetworkingEventDetailsUseCase {
  final SpeedNetworkingRepository repository;

  GetSpeedNetworkingEventDetailsUseCase(this.repository);

  Future<SpeedNetworkingEventEntity?> call(String eventId) {
    return repository.getEventDetails(eventId);
  }
}
