import '../entities/store_cart_entity.dart';
import '../repositories/store_repository.dart';

class RemoveCartItemUseCase {
  final StoreRepository repository;

  const RemoveCartItemUseCase(this.repository);

  Future<StoreCartEntity> call(String cartItemId) async {
    return repository.removeCartItem(cartItemId);
  }
}
