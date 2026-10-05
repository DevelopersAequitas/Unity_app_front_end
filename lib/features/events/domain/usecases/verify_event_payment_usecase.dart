import '../entities/event_registration_entity.dart';
import '../repositories/events_repository.dart';

class VerifyEventPaymentUseCase {
  final EventsRepository repository;

  const VerifyEventPaymentUseCase(this.repository);

  Future<EventRegistrationEntity> call({
    required String registrationId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return repository.verifyRazorpayPayment(
      registrationId: registrationId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }
}
