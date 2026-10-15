import '../entities/store_cart_entity.dart';
import '../repositories/store_repository.dart';

class UpdateCartItemUseCase {
  final StoreRepository repository;

  const UpdateCartItemUseCase(this.repository);

  Future<StoreCartEntity> call(String cartItemId, int quantity) async {
    return repository.updateCartItemQuantity(cartItemId, quantity);
  }
}
