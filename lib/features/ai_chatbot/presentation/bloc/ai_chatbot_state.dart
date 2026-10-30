import 'package:equatable/equatable.dart';
import '../../domain/entities/ai_chat_message_entity.dart';
import '../../domain/entities/ai_chat_session_entity.dart';
import '../../domain/entities/ai_chatbot_config_entity.dart';

enum AiChatbotStatus {
  initial,
  loading,
  success,
  error,
}

class AiChatbotState extends Equatable {
  final AiChatbotStatus status;
  final AiChatbotConfigEntity config;
  final List<AiChatMessageEntity> messages;
  final List<AiChatSessionEntity> sessions;
  final String? sessionId;
  final bool isSending;
  final String errorMessage;

  const AiChatbotState({
    this.status = AiChatbotStatus.initial,
    this.config = const AiChatbotConfigEntity(),
    this.messages = const [],
    this.sessions = const [],
    this.sessionId,
    this.isSending = false,
    this.errorMessage = '',
  });

  AiChatbotState copyWith({
    AiChatbotStatus? status,
    AiChatbotConfigEntity? config,
    List<AiChatMessageEntity>? messages,
    List<AiChatSessionEntity>? sessions,
    String? sessionId,
    bool? isSending,
    String? errorMessage,
  }) {
    return AiChatbotState(
      status: status ?? this.status,
      config: config ?? this.config,
      messages: messages ?? this.messages,
      sessions: sessions ?? this.sessions,
      sessionId: sessionId ?? this.sessionId,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        config,
        messages,
        sessions,
        sessionId,
        isSending,
        errorMessage,
      ];
}
