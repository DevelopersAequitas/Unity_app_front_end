import '../../domain/entities/chat_message_reaction_entity.dart';

class ChatMessageReactionModel extends ChatMessageReactionEntity {
  const ChatMessageReactionModel({
    required super.emoji,
    required super.userId,
    super.userName,
    super.isMine = false,
    super.createdAt,
  });

  factory ChatMessageReactionModel.fromJson(
    Map<String, dynamic> json, {
    String? currentUserId,
  }) {
    final emoji = (json['emoji'] ?? json['reaction'] ?? '').toString().trim();

    String userId = (json['user_id'] ?? json['userId'] ?? '').toString();
    String? userName =
        (json['user_name'] ?? json['userName'] ?? json['name'])?.toString();

    if (json['user'] is Map<String, dynamic>) {
      final userMap = json['user'] as Map<String, dynamic>;
      if (userId.isEmpty) {
        userId = (userMap['id'] ?? userMap['_id'] ?? '').toString();
      }
      userName ??= (userMap['display_name'] ??
              userMap['name'] ??
              userMap['first_name'])
          ?.toString();
    }

    final isMine = json['is_mine'] == true ||
        (currentUserId != null &&
            currentUserId.isNotEmpty &&
            userId == currentUserId);

    DateTime? createdAt;
    if (json['created_at'] != null) {
      createdAt = DateTime.tryParse(json['created_at'].toString());
    }

    return ChatMessageReactionModel(
      emoji: emoji,
      userId: userId,
      userName: userName,
      isMine: isMine,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'emoji': emoji,
        'user_id': userId,
        if (userName != null) 'user_name': userName,
        'is_mine': isMine,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };
}
