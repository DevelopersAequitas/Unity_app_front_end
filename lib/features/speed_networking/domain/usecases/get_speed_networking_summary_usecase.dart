import '../entities/speed_networking_summary_entity.dart';
import '../repositories/speed_networking_repository.dart';

class GetSpeedNetworkingSummaryUseCase {
  final SpeedNetworkingRepository repository;

  GetSpeedNetworkingSummaryUseCase(this.repository);

  Future<SpeedNetworkingSummaryEntity> call(String eventId) {
    return repository.getSummary(eventId);
  }
}
