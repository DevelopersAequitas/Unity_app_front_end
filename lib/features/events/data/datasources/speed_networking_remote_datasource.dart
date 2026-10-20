import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/speed_networking_event_details_model.dart';
import '../models/speed_networking_match_model.dart';

abstract class SpeedNetworkingRemoteDataSource {
  Future<SpeedNetworkingEventDetailsModel?> getActiveEvent();
  Future<SpeedNetworkingMatchModel?> joinEvent({required String eventId});
  Future<SpeedNetworkingMatchModel?> getNextMatch({required String eventId});
  Future<void> leaveEvent({required String eventId});
  Future<SpeedNetworkingMatchModel?> sendHeartbeat({required String eventId});
}

class SpeedNetworkingRemoteDataSourceImpl implements SpeedNetworkingRemoteDataSource {
  final DioClient _dioClient;

  SpeedNetworkingRemoteDataSourceImpl({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient();

  @override
  Future<SpeedNetworkingEventDetailsModel?> getActiveEvent() async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.speedNetworkingActiveEvent,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
          return SpeedNetworkingEventDetailsModel.fromJson(
            data['data'] as Map<String, dynamic>,
          );
        }
      }
      return null;
    } on DioException catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource getActiveEvent error: ${e.response?.data ?? e.message}');
      return null;
    } catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource getActiveEvent exception: $e');
      return null;
    }
  }

  @override
  Future<SpeedNetworkingMatchModel?> joinEvent({required String eventId}) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.speedNetworkingJoin(eventId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final payload = data['data'] is Map<String, dynamic>
              ? data['data'] as Map<String, dynamic>
              : data;
          return SpeedNetworkingMatchModel.fromJson(payload);
        }
      }
      return null;
    } on DioException catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource joinEvent error: ${e.response?.data ?? e.message}');
      return null;
    } catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource joinEvent exception: $e');
      return null;
    }
  }

  @override
  Future<SpeedNetworkingMatchModel?> getNextMatch({required String eventId}) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.speedNetworkingNextMatch(eventId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final payload = data['data'] is Map<String, dynamic>
              ? data['data'] as Map<String, dynamic>
              : data;
          return SpeedNetworkingMatchModel.fromJson(payload);
        }
      }
      return null;
    } on DioException catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource getNextMatch error: ${e.response?.data ?? e.message}');
      return null;
    } catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource getNextMatch exception: $e');
      return null;
    }
  }

  @override
  Future<void> leaveEvent({required String eventId}) async {
    try {
      await _dioClient.dio.post(
        ApiEndpoints.speedNetworkingLeave(eventId),
      );
    } catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource leaveEvent error: $e');
    }
  }

  @override
  Future<SpeedNetworkingMatchModel?> sendHeartbeat({required String eventId}) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.speedNetworkingHeartbeat(eventId),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final payload = data['data'] is Map<String, dynamic>
              ? data['data'] as Map<String, dynamic>
              : data;
          final hasMatchData = payload.containsKey('match') ||
              payload.containsKey('channel_id') ||
              payload.containsKey('round_phase') ||
              payload.containsKey('peer') ||
              (payload.containsKey('event') && payload['event'] is Map);
          if (hasMatchData) {
            return SpeedNetworkingMatchModel.fromJson(payload);
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('SpeedNetworkingRemoteDataSource sendHeartbeat error: $e');
      return null;
    }
  }
}
