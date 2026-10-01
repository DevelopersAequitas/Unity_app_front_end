import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/features/chat/domain/entities/chat_message_entity.dart';
import 'package:unity_app/features/chat/domain/entities/leadership_roster_entity.dart';
import '../../../domain/usecases/delete_leadership_message_usecase.dart';
import '../../../domain/usecases/get_leadership_messages_usecase.dart';
import '../../../domain/usecases/get_leadership_roster_usecase.dart';
import '../../../domain/usecases/mark_leadership_messages_read_usecase.dart';
import '../../../domain/usecases/send_leadership_message_usecase.dart';
import 'leadership_chat_event.dart';
import 'leadership_chat_state.dart';

class LeadershipChatBloc
    extends Bloc<LeadershipChatEvent, LeadershipChatState> {
  final GetLeadershipRosterUseCase getLeadershipRosterUseCase;
  final GetLeadershipMessagesUseCase getLeadershipMessagesUseCase;
  final SendLeadershipMessageUseCase sendLeadershipMessageUseCase;
  final MarkLeadershipMessagesReadUseCase markLeadershipMessagesReadUseCase;
  final DeleteLeadershipMessageUseCase deleteLeadershipMessageUseCase;

  Timer? _syncTimer;

  LeadershipChatBloc({
    required this.getLeadershipRosterUseCase,
    required this.getLeadershipMessagesUseCase,
    required this.sendLeadershipMessageUseCase,
    required this.markLeadershipMessagesReadUseCase,
    required this.deleteLeadershipMessageUseCase,
  }) : super(const LeadershipChatState()) {
    on<InitLeadershipChatEvent>(_onInitLeadershipChat);
    on<LoadLeadershipMessagesEvent>(_onLoadLeadershipMessages);
    on<SendLeadershipMessageEvent>(_onSendLeadershipMessage);
    on<SetLeadershipQuotedReplyEvent>(_onSetLeadershipQuotedReply);
    on<DeleteLeadershipMessageItemEvent>(_onDeleteLeadershipMessage);
    on<SyncLeadershipMessagesEvent>(_onSyncLeadershipMessages);
  }

  Future<void> _onInitLeadershipChat(
    InitLeadershipChatEvent event,
    Emitter<LeadershipChatState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LeadershipChatStatus.loading,
        circleId: event.circleId,
        circleName: event.circleName,
      ),
    );
    try {
      LeadershipRosterEntity? roster;
      try {
        roster = await getLeadershipRosterUseCase(event.circleId);
      } catch (_) {}

      List<ChatMessageEntity> messages = [];
      try {
        messages = await getLeadershipMessagesUseCase(
          event.circleId,
          page: 1,
          perPage: 20,
        );
      } catch (_) {}

      emit(
        state.copyWith(
          status: LeadershipChatStatus.success,
          roster: roster,
          messages: messages,
          currentPage: 1,
          hasReachedEnd: messages.length < 20,
        ),
      );

      final unreadIds = messages
          .where((m) => !m.isRead)
          .map((m) => m.id)
          .toList();
      if (unreadIds.isNotEmpty) {
        try {
          markLeadershipMessagesReadUseCase(event.circleId, unreadIds);
        } catch (_) {}
      }
      _startSyncTimer();
    } catch (e) {
      emit(
        state.copyWith(
          status: LeadershipChatStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _startSyncTimer() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!isClosed) {
        add(const SyncLeadershipMessagesEvent());
      }
    });
  }

  Future<void> _onSyncLeadershipMessages(
    SyncLeadershipMessagesEvent event,
    Emitter<LeadershipChatState> emit,
  ) async {
    if (state.circleId.isEmpty || state.isSending) return;

    try {
      final latestMessages = await getLeadershipMessagesUseCase(
        state.circleId,
        page: 1,
        perPage: 20,
      );
      if (latestMessages.isEmpty) {
        if (state.messages.isNotEmpty) {
          emit(state.copyWith(messages: const []));
        }
        return;
      }

      final existingIds = state.messages
          .map((m) => m.id)
          .where((id) => id.isNotEmpty)
          .toSet();
      final newItems = latestMessages
          .where((m) => !existingIds.contains(m.id))
          .toList();

      final latestMap = {
        for (var m in latestMessages)
          if (m.id.isNotEmpty) m.id: m,
      };

      DateTime? oldestPage1Time;
      for (final m in latestMessages) {
        if (oldestPage1Time == null || m.createdAt.isBefore(oldestPage1Time)) {
          oldestPage1Time = m.createdAt;
        }
      }

      bool hasReadStatusChange = false;
      bool hasDeletedMessages = false;
      final updatedExisting = <ChatMessageEntity>[];

      for (final m in state.messages) {
        if (m.id.isEmpty || m.id.startsWith('temp_')) {
          updatedExisting.add(m);
          continue;
        }

        if (latestMap.containsKey(m.id)) {
          final refreshed = latestMap[m.id]!;
          if (refreshed.isRead != m.isRead ||
              refreshed.readCount != m.readCount ||
              refreshed.isReadByMe != m.isReadByMe) {
            hasReadStatusChange = true;
            updatedExisting.add(
              m.copyWith(
                isRead: refreshed.isRead,
                readCount: refreshed.readCount,
                isReadByMe: refreshed.isReadByMe,
              ),
            );
          } else {
            updatedExisting.add(m);
          }
        } else {
          final wasCoveredByPage1 =
              latestMessages.length < 20 ||
              (oldestPage1Time != null &&
                  !m.createdAt.isBefore(oldestPage1Time));
          if (wasCoveredByPage1) {
            hasDeletedMessages = true;
          } else {
            updatedExisting.add(m);
          }
        }
      }

      if (newItems.isNotEmpty || hasDeletedMessages || hasReadStatusChange) {
        final merged = [...newItems, ...updatedExisting];
        emit(state.copyWith(messages: merged));
        final unreadIds = newItems
            .where((m) => !m.isRead)
            .map((m) => m.id)
            .toList();
        if (unreadIds.isNotEmpty) {
          markLeadershipMessagesReadUseCase(state.circleId, unreadIds);
        }
      }
    } catch (_) {}
  }

  Future<void> _onLoadLeadershipMessages(
    LoadLeadershipMessagesEvent event,
    Emitter<LeadershipChatState> emit,
  ) async {
    if (state.isLoadingMore || state.hasReachedEnd) return;
    final nextPage = event.isInitial ? 1 : state.currentPage + 1;
    if (!event.isInitial) emit(state.copyWith(isLoadingMore: true));
    try {
      final newMsgs = await getLeadershipMessagesUseCase(
        state.circleId,
        page: nextPage,
        perPage: 20,
      );
      final all = event.isInitial ? newMsgs : [...state.messages, ...newMsgs];
      emit(
        state.copyWith(
          messages: all,
          currentPage: nextPage,
          hasReachedEnd: newMsgs.length < 20,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onSendLeadershipMessage(
    SendLeadershipMessageEvent event,
    Emitter<LeadershipChatState> emit,
  ) async {
    if (state.isSending) return;
    emit(state.copyWith(isSending: true));
    try {
      final msg = await sendLeadershipMessageUseCase(
        state.circleId,
        messageText: event.messageText,
        messageType: event.messageType,
        replyToMessageId: event.replyToMessageId ?? state.quotedReply?.id,
        filePath: event.filePath,
      );
      emit(
        state.copyWith(
          isSending: false,
          clearQuotedReply: true,
          messages: [msg, ...state.messages],
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSending: false, errorMessage: e.toString()));
    }
  }

  void _onSetLeadershipQuotedReply(
    SetLeadershipQuotedReplyEvent event,
    Emitter<LeadershipChatState> emit,
  ) {
    emit(
      state.copyWith(
        quotedReply: event.quotedMessage,
        clearQuotedReply: event.quotedMessage == null,
      ),
    );
  }

  Future<void> _onDeleteLeadershipMessage(
    DeleteLeadershipMessageItemEvent event,
    Emitter<LeadershipChatState> emit,
  ) async {
    try {
      final ok = await deleteLeadershipMessageUseCase(
        state.circleId,
        event.messageId,
        forEveryone: event.forEveryone,
      );
      if (ok) {
        final updated = state.messages
            .where((m) => m.id != event.messageId)
            .toList();
        emit(state.copyWith(messages: updated));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _syncTimer?.cancel();
    return super.close();
  }
}
