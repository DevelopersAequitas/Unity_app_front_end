import 'package:equatable/equatable.dart';
import 'chat_attachment_entity.dart';
import 'chat_message_reaction_entity.dart';
import 'chat_user_entity.dart';

class ChatMessageEntity extends Equatable {
  final String id;
  final String? chatId;
  final String? circleId;
  final String senderId;
  final String content;
  final String? preview;
  final String messageType; // 'text', 'image', 'file', 'video'
  final List<ChatAttachmentEntity> attachments;
  final ChatUserEntity? sender;
  final ChatMessageEntity? replyToMessage;
  final String? replyToMessageId;
  final bool isMine;
  final bool isRead;
  final bool isReadByMe;
  final int readCount;
  final List<ChatMessageReactionEntity> reactions;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ChatMessageEntity({
    required this.id,
    this.chatId,
    this.circleId,
    required this.senderId,
    required this.content,
    this.preview,
    this.messageType = 'text',
    this.attachments = const [],
    this.sender,
    this.replyToMessage,
    this.replyToMessageId,
    this.isMine = false,
    this.isRead = false,
    this.isReadByMe = false,
    this.readCount = 0,
    this.reactions = const [],
    required this.createdAt,
    this.updatedAt,
  });

  /// Group reactions by emoji (e.g. {'❤️': [r1, r2], '👍': [r3]})
  Map<String, List<ChatMessageReactionEntity>> get groupedReactions {
    final map = <String, List<ChatMessageReactionEntity>>{};
    for (final r in reactions) {
      if (r.emoji.isNotEmpty) {
        map.putIfAbsent(r.emoji, () => []).add(r);
      }
    }
    return map;
  }

  /// Returns the emoji the current user reacted with on this message, if any
  String? get myReactionEmoji {
    for (final r in reactions) {
      if (r.isMine) return r.emoji;
    }
    return null;
  }

  ChatMessageEntity copyWith({
    String? id,
    String? chatId,
    String? circleId,
    String? senderId,
    String? content,
    String? preview,
    String? messageType,
    List<ChatAttachmentEntity>? attachments,
    ChatUserEntity? sender,
    ChatMessageEntity? replyToMessage,
    String? replyToMessageId,
    bool? isMine,
    bool? isRead,
    bool? isReadByMe,
    int? readCount,
    List<ChatMessageReactionEntity>? reactions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatMessageEntity(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      circleId: circleId ?? this.circleId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      preview: preview ?? this.preview,
      messageType: messageType ?? this.messageType,
      attachments: attachments ?? this.attachments,
      sender: sender ?? this.sender,
      replyToMessage: replyToMessage ?? this.replyToMessage,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      isMine: isMine ?? this.isMine,
      isRead: isRead ?? this.isRead,
      isReadByMe: isReadByMe ?? this.isReadByMe,
      readCount: readCount ?? this.readCount,
      reactions: reactions ?? this.reactions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        chatId,
        circleId,
        senderId,
        content,
        preview,
        messageType,
        attachments,
        sender,
        replyToMessage,
        replyToMessageId,
        isMine,
        isRead,
        isReadByMe,
        readCount,
        reactions,
        createdAt,
        updatedAt,
      ];
}
