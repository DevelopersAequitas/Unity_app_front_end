import 'package:equatable/equatable.dart';

class ChatMessageReactionEntity extends Equatable {
  final String emoji;
  final String userId;
  final String? userName;
  final bool isMine;
  final DateTime? createdAt;

  const ChatMessageReactionEntity({
    required this.emoji,
    required this.userId,
    this.userName,
    this.isMine = false,
    this.createdAt,
  });

  ChatMessageReactionEntity copyWith({
    String? emoji,
    String? userId,
    String? userName,
    bool? isMine,
    DateTime? createdAt,
  }) {
    return ChatMessageReactionEntity(
      emoji: emoji ?? this.emoji,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      isMine: isMine ?? this.isMine,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [emoji, userId, userName, isMine, createdAt];
}
