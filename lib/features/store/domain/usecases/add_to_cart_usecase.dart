import '../entities/store_cart_entity.dart';
import '../repositories/store_repository.dart';

class AddToCartUseCase {
  final StoreRepository repository;

  const AddToCartUseCase(this.repository);

  Future<StoreCartEntity> call({
    required String productId,
    String? variantId,
    int quantity = 1,
  }) async {
    return repository.addToCart(
      productId: productId,
      variantId: variantId,
      quantity: quantity,
    );
  }
}
