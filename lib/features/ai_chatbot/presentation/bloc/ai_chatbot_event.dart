import 'package:equatable/equatable.dart';

sealed class AiChatbotEvent extends Equatable {
  const AiChatbotEvent();

  @override
  List<Object?> get props => [];
}

class AiChatbotInitialized extends AiChatbotEvent {
  final bool forceRefresh;
  final String? initialPrompt;

  const AiChatbotInitialized({
    this.forceRefresh = false,
    this.initialPrompt,
  });

  @override
  List<Object?> get props => [forceRefresh, initialPrompt];
}

class AiChatbotConfigRefreshed extends AiChatbotEvent {
  const AiChatbotConfigRefreshed();
}

class AiChatbotMessageSent extends AiChatbotEvent {
  final String message;
  final String? audioPath;

  const AiChatbotMessageSent(this.message, {this.audioPath});

  @override
  List<Object?> get props => [message, audioPath];
}

class AiChatbotNewChatStarted extends AiChatbotEvent {
  const AiChatbotNewChatStarted();
}

class AiChatbotSessionSelected extends AiChatbotEvent {
  final String sessionId;

  const AiChatbotSessionSelected(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class AiChatbotSessionDeleted extends AiChatbotEvent {
  final String sessionId;

  const AiChatbotSessionDeleted(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class AiChatbotHistoryCleared extends AiChatbotEvent {
  const AiChatbotHistoryCleared();
}

class AiChatbotRetryRequested extends AiChatbotEvent {
  final String errorMessageId;

  const AiChatbotRetryRequested(this.errorMessageId);

  @override
  List<Object?> get props => [errorMessageId];
}
