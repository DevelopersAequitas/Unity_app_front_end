import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/speed_networking_event_model.dart';
import '../models/speed_networking_heartbeat_model.dart';
import '../models/speed_networking_match_model.dart';

abstract class SpeedNetworkingRemoteDataSource {
  Future<SpeedNetworkingEventModel?> getActiveEvent();
  Future<SpeedNetworkingMatchModel> joinEvent(String eventId);
  Future<SpeedNetworkingHeartbeatModel> sendHeartbeat(String eventId);
  Future<SpeedNetworkingMatchModel> getNextMatch(String eventId);
  Future<void> leaveEvent(String eventId);
}

class SpeedNetworkingRemoteDataSourceImpl
    implements SpeedNetworkingRemoteDataSource {
  final DioClient dioClient;

  SpeedNetworkingRemoteDataSourceImpl(this.dioClient);

  @override
  Future<SpeedNetworkingEventModel?> getActiveEvent() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingActiveEvent,
    );

    if (response.data != null && response.data is Map<String, dynamic>) {
      final json = response.data as Map<String, dynamic>;
      final rawData = json['data'];
      if (rawData != null && rawData is Map<String, dynamic>) {
        return SpeedNetworkingEventModel.fromJson(rawData);
      }
    }
    return null;
  }

  @override
  Future<SpeedNetworkingMatchModel> joinEvent(String eventId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingJoin(eventId),
    );

    final json = response.data as Map<String, dynamic>;
    final rawData = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return SpeedNetworkingMatchModel.fromJson(rawData);
  }

  @override
  Future<SpeedNetworkingHeartbeatModel> sendHeartbeat(String eventId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingHeartbeat(eventId),
    );

    final json = response.data as Map<String, dynamic>;
    return SpeedNetworkingHeartbeatModel.fromJson(json);
  }

  @override
  Future<SpeedNetworkingMatchModel> getNextMatch(String eventId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingNextMatch(eventId),
    );

    final json = response.data as Map<String, dynamic>;
    final rawData = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return SpeedNetworkingMatchModel.fromJson(rawData);
  }

  @override
  Future<void> leaveEvent(String eventId) async {
    await dioClient.dio.post(
      ApiEndpoints.speedNetworkingLeave(eventId),
    );
  }
}
