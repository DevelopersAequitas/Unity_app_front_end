import '../../domain/entities/ai_chat_session_entity.dart';

class AiChatSessionModel {
  final String sessionId;
  final String title;
  final String preview;
  final int messageCount;
  final DateTime? updatedAt;

  const AiChatSessionModel({
    required this.sessionId,
    required this.title,
    this.preview = '',
    this.messageCount = 0,
    this.updatedAt,
  });

  factory AiChatSessionModel.fromJson(Map<String, dynamic> json) {
    final sid = (json['session_id'] ?? json['sessionId'] ?? json['id'] ?? '')
        .toString()
        .trim();
    final titleRaw =
        (json['title'] ?? json['preview'] ?? 'Chat Session').toString().trim();
    final previewRaw = (json['preview'] ?? '').toString().trim();
    final countRaw = json['message_count'] ?? json['messageCount'] ?? 0;
    final count = countRaw is int
        ? countRaw
        : int.tryParse(countRaw.toString()) ?? 0;
    final updatedRaw =
        (json['updated_at'] ?? json['updatedAt'] ?? json['created_at'])
            ?.toString();

    return AiChatSessionModel(
      sessionId: sid,
      title: titleRaw.isNotEmpty ? titleRaw : 'Chat Session',
      preview: previewRaw,
      messageCount: count,
      updatedAt: updatedRaw != null ? DateTime.tryParse(updatedRaw) : null,
    );
  }

  AiChatSessionEntity toEntity() {
    return AiChatSessionEntity(
      sessionId: sessionId,
      title: title,
      preview: preview,
      messageCount: messageCount,
      updatedAt: updatedAt,
    );
  }
}
