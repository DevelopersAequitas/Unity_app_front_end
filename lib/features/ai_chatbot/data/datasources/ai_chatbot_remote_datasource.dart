import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/ai_chat_message_model.dart';
import '../models/ai_chat_session_model.dart';
import '../models/ai_chatbot_config_model.dart';
import 'ai_chatbot_logger.dart';

abstract class AiChatbotRemoteDataSource {
  Future<AiChatbotConfigModel> getConfig({bool forceRefresh = false});

  Future<List<AiChatMessageModel>> getHistory({String? sessionId});

  Future<List<AiChatSessionModel>> getSessions();

  Future<AiChatMessageModel> sendMessage({
    required String message,
    String? sessionId,
    String? audioPath,
  });

  Future<void> clearHistory({String? sessionId});
}

class AiChatbotRemoteDataSourceImpl implements AiChatbotRemoteDataSource {
  final DioClient _dioClient;
  AiChatbotConfigModel? _cachedConfig;

  AiChatbotRemoteDataSourceImpl(this._dioClient);

  @override
  Future<AiChatbotConfigModel> getConfig({bool forceRefresh = false}) async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.aiChatbotConfig,
        queryParameters: {'_t': DateTime.now().millisecondsSinceEpoch},
        options: Options(
          receiveTimeout: const Duration(seconds: 15),
          headers: const {
            'Cache-Control': 'no-cache, no-store, must-revalidate',
            'Pragma': 'no-cache',
          },
        ),
      );
      if (response.statusCode == 200 && response.data is Map) {
        final model = AiChatbotConfigModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        _cachedConfig = model;
        return model;
      }
    } catch (_) {}
    return _cachedConfig ?? const AiChatbotConfigModel();
  }

  @override
  Future<List<AiChatMessageModel>> getHistory({String? sessionId}) async {
    try {
      final params = (sessionId != null && sessionId.isNotEmpty)
          ? {'session_id': sessionId}
          : null;
      final response = await _dioClient.dio.get(
        ApiEndpoints.aiChatbotHistory,
        queryParameters: params,
      );
      if (response.statusCode == 200 && response.data != null) {
        final raw = response.data;
        List<dynamic> list = [];
        if (raw is Map) {
          final inner = raw['data'] ?? raw['messages'] ?? raw['history'];
          if (inner is List) {
            list = inner;
          } else if (inner is Map && inner['messages'] is List) {
            list = inner['messages'] as List;
          }
        } else if (raw is List) {
          list = raw;
        }
        return list
            .whereType<Map>()
            .map((e) => AiChatMessageModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<List<AiChatSessionModel>> getSessions() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.aiChatbotSessions);
      if (response.statusCode == 200 && response.data != null) {
        final raw = response.data;
        List<dynamic> list = [];
        if (raw is Map && raw['data'] is List) {
          list = raw['data'] as List;
        } else if (raw is List) {
          list = raw;
        }
        return list
            .whereType<Map>()
            .map((e) => AiChatSessionModel.fromJson(Map<String, dynamic>.from(e)))
            .where((s) => s.sessionId.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<AiChatMessageModel> sendMessage({
    required String message,
    String? sessionId,
    String? audioPath,
  }) async {
    String? audioBase64;
    if (audioPath != null && audioPath.isNotEmpty) {
      final file = File(audioPath);
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        audioBase64 = base64Encode(bytes);
      }
    }

    final payload = <String, dynamic>{
      'message': message,
      'prompt': message,
      if (sessionId != null && sessionId.isNotEmpty) 'session_id': sessionId,
      if (audioBase64 != null) ...{
        'audio_base64': audioBase64,
        'audio_mime_type': 'audio/mp4',
      },
    };

    try {
      AiChatbotLogger.request('POST', ApiEndpoints.aiChatbotMessage, {
        'message': message,
        if (sessionId != null && sessionId.isNotEmpty) 'session_id': sessionId,
        if (audioBase64 != null) 'has_audio': true,
      });
      final response = await _dioClient.dio.post(
        ApiEndpoints.aiChatbotMessage,
        data: payload,
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 45),
        ),
      );
      AiChatbotLogger.response(
        ApiEndpoints.aiChatbotMessage,
        response.statusCode,
        response.data,
      );
      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300 &&
          response.data is Map) {
        return AiChatMessageModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
    } on DioException catch (e, st) {
      AiChatbotLogger.error(
        'sendMessage (${e.response?.statusCode})',
        e.response?.data ?? e.message ?? e,
        st,
      );
      if (e.response?.statusCode == 404) {
        return _executeFallbackFlow(payload);
      }
      final errMsg = e.response?.data is Map
          ? (e.response!.data['message'] ?? e.message)
          : e.message;
      throw Exception(errMsg ?? 'Unable to reach PG Genie right now.');
    } catch (e, st) {
      AiChatbotLogger.error('sendMessage', e, st);
      rethrow;
    }

    return _executeFallbackFlow(payload);
  }

  Future<AiChatMessageModel> _executeFallbackFlow(
    Map<String, dynamic> payload,
  ) async {
    AiChatbotLogger.request('POST [FALLBACK]', ApiEndpoints.aiChatbotExecute, payload);
    final response = await _dioClient.dio.post(
      ApiEndpoints.aiChatbotExecute,
      data: payload,
      options: Options(
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 45),
      ),
    );
    AiChatbotLogger.response(
      ApiEndpoints.aiChatbotExecute,
      response.statusCode,
      response.data,
    );
    if (response.data is Map) {
      return AiChatMessageModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    }
    throw Exception('Unexpected response from AI service.');
  }

  @override
  Future<void> clearHistory({String? sessionId}) async {
    try {
      final data = <String, dynamic>{
        if (sessionId != null && sessionId.isNotEmpty) 'session_id': sessionId,
      };
      await _dioClient.dio.post(
        ApiEndpoints.aiChatbotClearHistory,
        data: data,
      );
    } catch (_) {}
  }
}
