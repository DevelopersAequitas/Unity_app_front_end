import '../entities/store_order_entity.dart';
import '../repositories/store_repository.dart';

class PlaceOrderUseCase {
  final StoreRepository repository;

  const PlaceOrderUseCase(this.repository);

  Future<StoreOrderEntity> call({
    required String quoteId,
    required String quoteToken,
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
    String? verificationToken,
  }) async {
    return repository.placeOrder(
      quoteId: quoteId,
      quoteToken: quoteToken,
      deliveryType: deliveryType,
      addressId: addressId,
      pickupPointId: pickupPointId,
      verificationToken: verificationToken,
    );
  }
}
