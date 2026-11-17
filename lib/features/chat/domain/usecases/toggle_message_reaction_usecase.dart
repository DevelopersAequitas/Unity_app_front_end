import '../repositories/chat_repository.dart';

class ToggleMessageReactionUseCase {
  final ChatRepository repository;

  ToggleMessageReactionUseCase({required this.repository});

  Future<bool> call(String messageId, {required String emoji}) {
    return repository.toggleMessageReaction(messageId, emoji: emoji);
  }
}
