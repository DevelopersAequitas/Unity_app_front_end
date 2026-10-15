import '../entities/store_pickup_point_entity.dart';
import '../repositories/store_repository.dart';

class GetPickupPointsUseCase {
  final StoreRepository repository;

  const GetPickupPointsUseCase(this.repository);

  Future<List<StorePickupPointEntity>> call([String? pincode]) async {
    return repository.getPickupPoints(pincode);
  }
}
