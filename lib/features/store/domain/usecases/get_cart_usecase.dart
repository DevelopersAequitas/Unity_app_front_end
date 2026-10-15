import '../entities/store_cart_entity.dart';
import '../repositories/store_repository.dart';

class GetCartUseCase {
  final StoreRepository repository;

  const GetCartUseCase(this.repository);

  Future<StoreCartEntity> call() async {
    return repository.getCart();
  }
}
