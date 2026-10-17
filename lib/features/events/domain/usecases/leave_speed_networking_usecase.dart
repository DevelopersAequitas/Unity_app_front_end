import '../repositories/speed_networking_repository.dart';

class LeaveSpeedNetworkingUseCase {
  final SpeedNetworkingRepository _repository;

  LeaveSpeedNetworkingUseCase(this._repository);

  Future<void> call({required String eventId}) {
    return _repository.leaveEvent(eventId: eventId);
  }
}
