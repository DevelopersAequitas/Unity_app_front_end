import '../../domain/entities/ai_chat_message_entity.dart';
import '../../domain/entities/ai_chat_session_entity.dart';
import '../../domain/entities/ai_chatbot_config_entity.dart';
import '../../domain/repositories/ai_chatbot_repository.dart';
import '../datasources/ai_chatbot_remote_datasource.dart';

class AiChatbotRepositoryImpl implements AiChatbotRepository {
  final AiChatbotRemoteDataSource _remoteDataSource;

  const AiChatbotRepositoryImpl(this._remoteDataSource);

  @override
  Future<AiChatbotConfigEntity> getConfig({bool forceRefresh = false}) async {
    final model = await _remoteDataSource.getConfig(forceRefresh: forceRefresh);
    return model.toEntity();
  }

  @override
  Future<List<AiChatMessageEntity>> getHistory({String? sessionId}) async {
    final models = await _remoteDataSource.getHistory(sessionId: sessionId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<AiChatSessionEntity>> getSessions() async {
    final models = await _remoteDataSource.getSessions();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<AiChatMessageEntity> sendMessage({
    required String message,
    String? sessionId,
    String? audioPath,
  }) async {
    final model = await _remoteDataSource.sendMessage(
      message: message,
      sessionId: sessionId,
      audioPath: audioPath,
    );
    return model.toEntity();
  }

  @override
  Future<void> clearHistory({String? sessionId}) {
    return _remoteDataSource.clearHistory(sessionId: sessionId);
  }
}

