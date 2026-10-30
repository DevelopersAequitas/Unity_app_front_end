import 'package:equatable/equatable.dart';
import 'ai_chat_attachment_entity.dart';

class AiChatMessageEntity extends Equatable {
  final String id;
  final String sessionId;
  final String role;
  final String content;
  final DateTime createdAt;
  final List<AiChatAttachmentEntity> attachments;
  final List<String> suggestedFollowUps;
  final bool isError;
  final String? retryText;
  final String? audioPath;
  final String? retryAudioPath;

  const AiChatMessageEntity({
    required this.id,
    this.sessionId = '',
    required this.role,
    required this.content,
    required this.createdAt,
    this.attachments = const [],
    this.suggestedFollowUps = const [],
    this.isError = false,
    this.retryText,
    this.audioPath,
    this.retryAudioPath,
  });

  bool get isUser => role.toLowerCase() == 'user';

  @override
  List<Object?> get props => [
        id,
        sessionId,
        role,
        content,
        createdAt,
        attachments,
        suggestedFollowUps,
        isError,
        retryText,
        audioPath,
        retryAudioPath,
      ];
}

