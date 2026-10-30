import '../repositories/ai_chatbot_repository.dart';

class ClearAiChatHistoryUseCase {
  final AiChatbotRepository _repository;

  const ClearAiChatHistoryUseCase(this._repository);

  Future<void> call({String? sessionId}) {
    return _repository.clearHistory(sessionId: sessionId);
  }
}

