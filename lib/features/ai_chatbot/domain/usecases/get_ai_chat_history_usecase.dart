import '../entities/ai_chat_message_entity.dart';
import '../entities/ai_chat_session_entity.dart';
import '../repositories/ai_chatbot_repository.dart';

class GetAiChatHistoryUseCase {
  final AiChatbotRepository _repository;

  const GetAiChatHistoryUseCase(this._repository);

  Future<List<AiChatMessageEntity>> call({String? sessionId}) {
    return _repository.getHistory(sessionId: sessionId);
  }

  Future<List<AiChatSessionEntity>> getSessions() {
    return _repository.getSessions();
  }
}

