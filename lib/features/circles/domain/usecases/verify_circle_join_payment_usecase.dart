import '../entities/circle_join_request_entity.dart';
import '../repositories/circles_repository.dart';

class VerifyCircleJoinPaymentUseCase {
  final CirclesRepository repository;

  VerifyCircleJoinPaymentUseCase(this.repository);

  Future<CircleJoinRequestEntity> call(
    String requestId, {
    String? razorpayPaymentId,
    String? razorpayOrderId,
    String? razorpaySignature,
    String? hostedPageId,
  }) {
    return repository.verifyPaymentCircleJoinRequest(
      requestId,
      razorpayPaymentId: razorpayPaymentId,
      razorpayOrderId: razorpayOrderId,
      razorpaySignature: razorpaySignature,
      hostedPageId: hostedPageId,
    );
  }
}
