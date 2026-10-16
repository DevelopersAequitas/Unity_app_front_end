import '../../domain/entities/event_entity.dart';
import '../../domain/entities/event_registration_entity.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_remote_datasource.dart';

class EventsRepositoryImpl implements EventsRepository {
  final EventsRemoteDataSource remoteDataSource;

  const EventsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Map<String, List<EventEntity>>> getAllEvents({
    String? circleId,
    String? status,
  }) async {
    return remoteDataSource.getAllEvents(
      circleId: circleId,
      status: status,
    );
  }

  @override
  Future<EventEntity> getEventOccurrenceDetail({
    required String eventId,
    required String occurrenceId,
  }) async {
    return remoteDataSource.getEventOccurrenceDetail(
      eventId: eventId,
      occurrenceId: occurrenceId,
    );
  }

  @override
  Future<EventRegistrationEntity> registerEvent({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
    String? reason,
    String? categoryId,
  }) async {
    return remoteDataSource.registerEvent(
      eventId: eventId,
      occurrenceId: occurrenceId,
      couponCode: couponCode,
      reason: reason,
      categoryId: categoryId,
    );
  }

  @override
  Future<EventRegistrationEntity> registerVisitorEvent({
    required String eventId,
    required String occurrenceId,
    required Map<String, dynamic> visitorData,
    String? couponCode,
  }) async {
    return remoteDataSource.registerVisitorEvent(
      eventId: eventId,
      occurrenceId: occurrenceId,
      visitorData: visitorData,
      couponCode: couponCode,
    );
  }

  @override
  Future<EventRegistrationEntity> registerVisitorEventAsUser({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
  }) async {
    return remoteDataSource.registerVisitorEventAsUser(
      eventId: eventId,
      occurrenceId: occurrenceId,
      couponCode: couponCode,
    );
  }

  @override
  Future<EventRegistrationEntity> checkPaymentStatus(String registrationId) async {
    return remoteDataSource.checkPaymentStatus(registrationId);
  }

  @override
  Future<EventRegistrationEntity> verifyRazorpayPayment({
    required String registrationId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    return remoteDataSource.verifyRazorpayPayment(
      registrationId: registrationId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }

  @override
  Future<List<EventRegistrationEntity>> getMyEventsWithQr() async {
    return remoteDataSource.getMyEventsWithQr();
  }

  @override
  Future<EventTicketInfo> attendEvent(String eventId) async {
    return remoteDataSource.attendEvent(eventId);
  }

  @override
  Future<void> joinRequestEvent(String eventId, {String? note}) async {
    return remoteDataSource.joinRequestEvent(eventId, note: note);
  }

  @override
  Future<Map<String, dynamic>> createEventPaymentOrder(
    String eventId, {
    String? referralCode,
  }) async {
    return remoteDataSource.createEventPaymentOrder(
      eventId,
      referralCode: referralCode,
    );
  }

  @override
  Future<EventTicketInfo> verifyEventPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    return remoteDataSource.verifyEventPayment(
      eventId: eventId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
  }

  @override
  Future<bool> submitEventFeedback({
    required String eventId,
    String? occurrenceId,
    required int rating,
    String? feedback,
    List<String>? tags,
    bool? wouldRecommend,
  }) async {
    return remoteDataSource.submitEventFeedback(
      eventId: eventId,
      occurrenceId: occurrenceId,
      rating: rating,
      feedback: feedback,
      tags: tags,
      wouldRecommend: wouldRecommend,
    );
  }

  @override
  Future<Map<String, dynamic>?> getEventFeedback({
    required String eventId,
  }) async {
    return remoteDataSource.getEventFeedback(eventId: eventId);
  }
}
