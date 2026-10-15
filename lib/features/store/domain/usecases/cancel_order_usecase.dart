import '../repositories/store_repository.dart';

class CancelOrderUseCase {
  final StoreRepository repository;

  const CancelOrderUseCase(this.repository);

  Future<bool> call(String id, String reason) async {
    return repository.cancelOrder(id, reason);
  }
}
