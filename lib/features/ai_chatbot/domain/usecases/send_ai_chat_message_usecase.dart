import '../entities/ai_chat_message_entity.dart';
import '../repositories/ai_chatbot_repository.dart';

class SendAiChatMessageUseCase {
  final AiChatbotRepository _repository;

  const SendAiChatMessageUseCase(this._repository);

  Future<AiChatMessageEntity> call({
    required String message,
    String? sessionId,
    String? audioPath,
  }) {
    return _repository.sendMessage(
      message: message,
      sessionId: sessionId,
      audioPath: audioPath,
    );
  }
}

