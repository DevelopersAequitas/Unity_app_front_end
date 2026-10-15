import '../entities/store_order_entity.dart';
import '../repositories/store_repository.dart';

class GetOrderDetailUseCase {
  final StoreRepository repository;

  const GetOrderDetailUseCase(this.repository);

  Future<StoreOrderEntity> call(String id) async {
    return repository.getOrderDetail(id);
  }
}
