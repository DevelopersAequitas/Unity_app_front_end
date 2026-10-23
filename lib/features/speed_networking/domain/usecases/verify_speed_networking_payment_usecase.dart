import '../repositories/speed_networking_repository.dart';

class VerifySpeedNetworkingPaymentUseCase {
  final SpeedNetworkingRepository repository;

  VerifySpeedNetworkingPaymentUseCase(this.repository);

  Future<bool> call({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return repository.verifyPayment(
      eventId: eventId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }
}
