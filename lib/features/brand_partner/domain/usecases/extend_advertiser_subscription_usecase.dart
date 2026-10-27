import '../entities/advertiser_payment_order_entity.dart';
import '../repositories/brand_partner_repository.dart';

class ExtendAdvertiserSubscriptionUseCase {
  final BrandPartnerRepository repository;

  const ExtendAdvertiserSubscriptionUseCase(this.repository);

  Future<AdvertiserPaymentOrderEntity> call({
    required String packageId,
    String? partnerId,
    String? subscriptionId,
    String? applicationId,
    int durationMonths = 1,
  }) {
    return repository.extendSubscription(
      packageId: packageId,
      partnerId: partnerId,
      subscriptionId: subscriptionId,
      applicationId: applicationId,
      durationMonths: durationMonths,
    );
  }
}
