import '../entities/store_quote_entity.dart';
import '../repositories/store_repository.dart';

class CreateCheckoutQuoteUseCase {
  final StoreRepository repository;

  const CreateCheckoutQuoteUseCase(this.repository);

  Future<StoreQuoteEntity> call({
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
  }) async {
    return repository.createCheckoutQuote(
      deliveryType: deliveryType,
      addressId: addressId,
      pickupPointId: pickupPointId,
    );
  }
}
