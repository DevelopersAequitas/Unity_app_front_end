import '../entities/store_order_entity.dart';
import '../repositories/store_repository.dart';

class GetOrdersUseCase {
  final StoreRepository repository;

  const GetOrdersUseCase(this.repository);

  Future<List<StoreOrderEntity>> call({
    int page = 1,
    int perPage = 20,
    String? status,
  }) async {
    return repository.getOrders(page: page, perPage: perPage, status: status);
  }
}
