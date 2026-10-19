import '../entities/speed_networking_event_details_entity.dart';
import '../entities/speed_networking_match_entity.dart';

abstract class SpeedNetworkingRepository {
  Future<SpeedNetworkingEventDetailsEntity?> getActiveEvent();
  Future<SpeedNetworkingMatchEntity?> joinEvent({required String eventId});
  Future<SpeedNetworkingMatchEntity?> getNextMatch({required String eventId});
  Future<void> leaveEvent({required String eventId});
  Future<SpeedNetworkingMatchEntity?> sendHeartbeat({required String eventId});
}

