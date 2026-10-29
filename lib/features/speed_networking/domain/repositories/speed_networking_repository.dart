import '../entities/speed_networking_event_entity.dart';
import '../entities/speed_networking_heartbeat_entity.dart';
import '../entities/speed_networking_match_entity.dart';
import '../entities/speed_networking_summary_entity.dart';

abstract class SpeedNetworkingRepository {
  Future<SpeedNetworkingEventEntity?> getActiveEvent();
  Future<SpeedNetworkingEventEntity?> getEventDetails(String eventId);
  Future<SpeedNetworkingMatchEntity> joinEvent(String eventId);
  Future<bool> verifyPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
  Future<SpeedNetworkingHeartbeatEntity> sendHeartbeat(
    String eventId, {
    String? userStatus,
    int? breakRemainingSeconds,
  });
  Future<Map<String, dynamic>> registerEvent(String eventId);
  Future<SpeedNetworkingMatchEntity> getNextMatch(String eventId);
  Future<void> leaveEvent(String eventId);
  Future<SpeedNetworkingSummaryEntity> getSummary(String eventId);
  Future<List<Map<String, dynamic>>> getHistory({int page = 1, int perPage = 15});
}
