import '../entities/subscription_status_entity.dart';
import '../repositories/membership_repository.dart';

class VerifyMembershipPaymentUseCase {
  final MembershipRepository repository;

  VerifyMembershipPaymentUseCase(this.repository);

  Future<SubscriptionStatusEntity> call({
    required String orderId,
    required String paymentId,
    required String signature,
    String? gstNumber,
  }) {
    return repository.verifyPayment(
      orderId: orderId,
      paymentId: paymentId,
      signature: signature,
      gstNumber: gstNumber,
    );
  }
}
