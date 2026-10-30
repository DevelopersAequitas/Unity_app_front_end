import 'package:equatable/equatable.dart';

class AiChatSessionEntity extends Equatable {
  final String sessionId;
  final String title;
  final String preview;
  final int messageCount;
  final DateTime? updatedAt;

  const AiChatSessionEntity({
    required this.sessionId,
    required this.title,
    this.preview = '',
    this.messageCount = 0,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        sessionId,
        title,
        preview,
        messageCount,
        updatedAt,
      ];
}
