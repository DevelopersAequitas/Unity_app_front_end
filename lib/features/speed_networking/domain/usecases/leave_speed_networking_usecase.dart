import '../repositories/speed_networking_repository.dart';

class LeaveSpeedNetworkingUseCase {
  final SpeedNetworkingRepository repository;

  LeaveSpeedNetworkingUseCase(this.repository);

  Future<void> call(String eventId) {
    return repository.leaveEvent(eventId);
  }
}
