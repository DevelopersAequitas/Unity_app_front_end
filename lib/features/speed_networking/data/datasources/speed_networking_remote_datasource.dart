import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/speed_networking_event_model.dart';
import '../models/speed_networking_heartbeat_model.dart';
import '../models/speed_networking_match_model.dart';
import '../models/speed_networking_summary_model.dart';

abstract class SpeedNetworkingRemoteDataSource {
  Future<SpeedNetworkingEventModel?> getActiveEvent();
  Future<SpeedNetworkingEventModel?> getEventDetails(String eventId);
  Future<SpeedNetworkingMatchModel> joinEvent(String eventId);
  Future<bool> verifyPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
  Future<SpeedNetworkingHeartbeatModel> sendHeartbeat(String eventId);
  Future<SpeedNetworkingMatchModel> getNextMatch(String eventId);
  Future<void> leaveEvent(String eventId);
  Future<SpeedNetworkingSummaryModel> getSummary(String eventId);
}

class SpeedNetworkingRemoteDataSourceImpl
    implements SpeedNetworkingRemoteDataSource {
  final DioClient dioClient;

  SpeedNetworkingRemoteDataSourceImpl(this.dioClient);

  @override
  Future<SpeedNetworkingEventModel?> getActiveEvent() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingActiveEvent,
      queryParameters: {
        '_t': DateTime.now().millisecondsSinceEpoch,
      },
      options: Options(
        headers: const {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
        },
      ),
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
  Future<SpeedNetworkingEventModel?> getEventDetails(String eventId) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingEventDetails(eventId),
      queryParameters: {
        '_t': DateTime.now().millisecondsSinceEpoch,
      },
    );

    if (response.data != null && response.data is Map<String, dynamic>) {
      final json = response.data as Map<String, dynamic>;
      final rawData = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;
      return SpeedNetworkingEventModel.fromJson(rawData);
    }
    return null;
  }

  @override
  Future<SpeedNetworkingMatchModel> joinEvent(String eventId) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.speedNetworkingJoin(eventId),
      );

      final json = response.data as Map<String, dynamic>;
      final rawData = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;

      if (json['status'] != null && rawData['status'] == null) {
        rawData['status'] = json['status'];
      }
      if (json['requires_payment'] != null && rawData['requires_payment'] == null) {
        rawData['requires_payment'] = json['requires_payment'];
      }
      if (json['message'] != null && rawData['message'] == null) {
        rawData['message'] = json['message'];
      }

      return SpeedNetworkingMatchModel.fromJson(rawData);
    } on DioException catch (e) {
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        final json = e.response!.data as Map<String, dynamic>;
        return SpeedNetworkingMatchModel.fromJson(json);
      }
      rethrow;
    }
  }

  @override
  Future<bool> verifyPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.speedNetworkingVerifyPayment(eventId),
      data: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
    );

    if (response.data != null && response.data is Map<String, dynamic>) {
      final json = response.data as Map<String, dynamic>;
      final isSuccess = json['success'] == true || json['status'] == 'success';
      final data = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null;
      final isPaid = data?['is_paid'] == true ||
          data?['payment_status'] == 'paid' ||
          data?['can_join'] == true;
      return isSuccess && (isPaid || data == null);
    }
    return false;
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

  @override
  Future<SpeedNetworkingSummaryModel> getSummary(String eventId) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.speedNetworkingSummary(eventId),
    );

    final json = response.data as Map<String, dynamic>;
    return SpeedNetworkingSummaryModel.fromJson(json);
  }
}
