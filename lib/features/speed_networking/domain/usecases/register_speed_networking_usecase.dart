import '../repositories/speed_networking_repository.dart';

class RegisterSpeedNetworkingUseCase {
  final SpeedNetworkingRepository repository;

  RegisterSpeedNetworkingUseCase(this.repository);

  Future<Map<String, dynamic>> call(String eventId) {
    return repository.registerEvent(eventId);
  }
}
