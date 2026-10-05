import '../entities/membership_payment_order_entity.dart';
import '../repositories/membership_repository.dart';

class CreateMembershipPaymentOrderUseCase {
  final MembershipRepository repository;

  CreateMembershipPaymentOrderUseCase(this.repository);

  Future<MembershipPaymentOrderEntity> call({
    required String membershipPlanId,
    String? gstNumber,
  }) {
    return repository.createPaymentOrder(
      membershipPlanId: membershipPlanId,
      gstNumber: gstNumber,
    );
  }
}
