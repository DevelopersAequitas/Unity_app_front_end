import '../entities/advertiser_payment_result_entity.dart';
import '../repositories/brand_partner_repository.dart';

class VerifyAdvertiserPaymentUseCase {
  final BrandPartnerRepository repository;

  const VerifyAdvertiserPaymentUseCase(this.repository);

  Future<AdvertiserPaymentResultEntity> call({
    required String paymentId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return repository.verifyPayment(
      paymentId: paymentId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }
}
