import '../entities/store_tracking_entity.dart';
import '../repositories/store_repository.dart';

class GetOrderTrackingUseCase {
  final StoreRepository repository;

  const GetOrderTrackingUseCase(this.repository);

  Future<StoreTrackingEntity> call(String id) async {
    return repository.getOrderTracking(id);
  }
}
