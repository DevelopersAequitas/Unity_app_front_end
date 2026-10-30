import '../entities/ai_chatbot_config_entity.dart';
import '../repositories/ai_chatbot_repository.dart';

class GetAiChatbotConfigUseCase {
  final AiChatbotRepository _repository;

  const GetAiChatbotConfigUseCase(this._repository);

  Future<AiChatbotConfigEntity> call({bool forceRefresh = false}) {
    return _repository.getConfig(forceRefresh: forceRefresh);
  }
}

