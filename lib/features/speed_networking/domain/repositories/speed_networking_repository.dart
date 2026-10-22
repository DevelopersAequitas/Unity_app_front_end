import '../entities/speed_networking_event_entity.dart';
import '../entities/speed_networking_heartbeat_entity.dart';
import '../entities/speed_networking_match_entity.dart';

abstract class SpeedNetworkingRepository {
  Future<SpeedNetworkingEventEntity?> getActiveEvent();
  Future<SpeedNetworkingMatchEntity> joinEvent(String eventId);
  Future<SpeedNetworkingHeartbeatEntity> sendHeartbeat(String eventId);
  Future<SpeedNetworkingMatchEntity> getNextMatch(String eventId);
  Future<void> leaveEvent(String eventId);
}
