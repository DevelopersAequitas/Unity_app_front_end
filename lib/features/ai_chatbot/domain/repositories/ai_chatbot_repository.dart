import '../entities/ai_chat_message_entity.dart';
import '../entities/ai_chat_session_entity.dart';
import '../entities/ai_chatbot_config_entity.dart';

abstract class AiChatbotRepository {
  Future<AiChatbotConfigEntity> getConfig({bool forceRefresh = false});

  Future<List<AiChatMessageEntity>> getHistory({String? sessionId});

  Future<List<AiChatSessionEntity>> getSessions();

  Future<AiChatMessageEntity> sendMessage({
    required String message,
    String? sessionId,
    String? audioPath,
  });

  Future<void> clearHistory({String? sessionId});
}

