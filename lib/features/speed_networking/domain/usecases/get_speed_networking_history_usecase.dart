import '../repositories/speed_networking_repository.dart';

class GetSpeedNetworkingHistoryUseCase {
  final SpeedNetworkingRepository repository;

  GetSpeedNetworkingHistoryUseCase(this.repository);

  Future<List<Map<String, dynamic>>> call({int page = 1, int perPage = 15}) {
    return repository.getHistory(page: page, perPage: perPage);
  }
}

