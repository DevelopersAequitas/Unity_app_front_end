import '../entities/advertiser_payment_order_entity.dart';
import '../repositories/brand_partner_repository.dart';

class CreateAdvertiserPaymentOrderUseCase {
  final BrandPartnerRepository repository;

  const CreateAdvertiserPaymentOrderUseCase(this.repository);

  Future<AdvertiserPaymentOrderEntity> call(String applicationId) {
    return repository.createPaymentOrder(applicationId);
  }
}
