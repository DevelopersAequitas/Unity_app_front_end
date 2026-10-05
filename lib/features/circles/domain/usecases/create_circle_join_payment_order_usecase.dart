import '../entities/circle_payment_order_entity.dart';
import '../repositories/circles_repository.dart';

class CreateCircleJoinPaymentOrderUseCase {
  final CirclesRepository repository;

  const CreateCircleJoinPaymentOrderUseCase(this.repository);

  Future<CirclePaymentOrderEntity> call(String requestId) {
    return repository.createCircleJoinPaymentOrder(requestId);
  }
}
