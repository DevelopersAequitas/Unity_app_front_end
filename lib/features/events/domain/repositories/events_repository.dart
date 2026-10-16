import '../entities/event_entity.dart';
import '../entities/event_registration_entity.dart';

abstract class EventsRepository {
  Future<Map<String, List<EventEntity>>> getAllEvents({
    String? circleId,
    String? status,
  });

  Future<EventEntity> getEventOccurrenceDetail({
    required String eventId,
    required String occurrenceId,
  });

  Future<EventRegistrationEntity> registerEvent({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
    String? reason,
    String? categoryId,
  });

  Future<EventRegistrationEntity> registerVisitorEvent({
    required String eventId,
    required String occurrenceId,
    required Map<String, dynamic> visitorData,
    String? couponCode,
  });

  Future<EventRegistrationEntity> registerVisitorEventAsUser({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
  });

  Future<EventRegistrationEntity> checkPaymentStatus(String registrationId);

  Future<EventRegistrationEntity> verifyRazorpayPayment({
    required String registrationId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<List<EventRegistrationEntity>> getMyEventsWithQr();

  Future<EventTicketInfo> attendEvent(String eventId);

  Future<void> joinRequestEvent(String eventId, {String? note});

  Future<Map<String, dynamic>> createEventPaymentOrder(
    String eventId, {
    String? referralCode,
  });

  Future<EventTicketInfo> verifyEventPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<bool> submitEventFeedback({
    required String eventId,
    String? occurrenceId,
    required int rating,
    String? feedback,
    List<String>? tags,
    bool? wouldRecommend,
  });

  Future<Map<String, dynamic>?> getEventFeedback({
    required String eventId,
  });
}
