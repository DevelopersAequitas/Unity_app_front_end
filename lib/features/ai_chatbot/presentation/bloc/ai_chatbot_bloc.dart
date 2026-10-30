import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../data/datasources/ai_chatbot_logger.dart';
import '../../domain/entities/ai_chat_message_entity.dart';
import '../../domain/usecases/clear_ai_chat_history_usecase.dart';
import '../../domain/usecases/get_ai_chat_history_usecase.dart';
import '../../domain/usecases/get_ai_chatbot_config_usecase.dart';
import '../../domain/usecases/send_ai_chat_message_usecase.dart';
import 'ai_chatbot_event.dart';
import 'ai_chatbot_state.dart';

class AiChatbotBloc extends Bloc<AiChatbotEvent, AiChatbotState> {
  static const String _voiceCacheKey = 'pg_genie_voice_paths';
  static String _retryCacheKey(String sid) => 'pg_genie_retry_${sid.isEmpty ? "default" : sid}';

  final GetAiChatbotConfigUseCase getConfigUseCase;
  final GetAiChatHistoryUseCase getHistoryUseCase;
  final SendAiChatMessageUseCase sendMessageUseCase;
  final ClearAiChatHistoryUseCase clearHistoryUseCase;

  AiChatbotBloc({
    required this.getConfigUseCase,
    required this.getHistoryUseCase,
    required this.sendMessageUseCase,
    required this.clearHistoryUseCase,
  }) : super(const AiChatbotState()) {
    on<AiChatbotInitialized>(_onInitialized);
    on<AiChatbotConfigRefreshed>(_onConfigRefreshed);
    on<AiChatbotMessageSent>(_onMessageSent);
    on<AiChatbotNewChatStarted>(_onNewChatStarted);
    on<AiChatbotSessionSelected>(_onSessionSelected);
    on<AiChatbotSessionDeleted>(_onSessionDeleted);
    on<AiChatbotHistoryCleared>(_onHistoryCleared);
    on<AiChatbotRetryRequested>(_onRetryRequested);
  }

  Box? get _cacheBox {
    try {
      if (Hive.isBoxOpen(AppCacheBoxes.chatBox)) return Hive.box(AppCacheBoxes.chatBox);
      if (Hive.isBoxOpen(AppCacheBoxes.authBox)) return Hive.box(AppCacheBoxes.authBox);
    } catch (_) {}
    return null;
  }

  List<String> _getSavedVoicePaths() {
    final raw = _cacheBox?.get(_voiceCacheKey);
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return [];
  }

  void _saveVoicePath(String path) {
    final current = _getSavedVoicePaths();
    if (!current.contains(path)) {
      current.add(path);
      _cacheBox?.put(_voiceCacheKey, current);
    }
  }

  void _savePendingRetry(String sid, String text, String? audioPath) {
    _cacheBox?.put(_retryCacheKey(sid), {
      'text': text,
      'audioPath': audioPath,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _clearPendingRetry(String sid) {
    _cacheBox?.delete(_retryCacheKey(sid));
    _cacheBox?.delete(_retryCacheKey(''));
  }

  Future<void> _onConfigRefreshed(
    AiChatbotConfigRefreshed event,
    Emitter<AiChatbotState> emit,
  ) async {
    try {
      final config = await getConfigUseCase(forceRefresh: true);
      if (config != state.config) emit(state.copyWith(config: config));
    } catch (_) {}
  }

  Future<void> _onInitialized(
    AiChatbotInitialized event,
    Emitter<AiChatbotState> emit,
  ) async {
    if (state.status == AiChatbotStatus.initial) {
      emit(state.copyWith(status: AiChatbotStatus.loading, errorMessage: ''));
    }

    try {
      final config = await getConfigUseCase(forceRefresh: true);
      final sessions = await getHistoryUseCase.getSessions();
      final rawHistory = await getHistoryUseCase(sessionId: state.sessionId);
      final resolvedSession = rawHistory.isNotEmpty
          ? rawHistory.last.sessionId
          : (state.sessionId ?? '');
      final history = _normalizeHistoryWithRetry(rawHistory, resolvedSession);

      emit(
        state.copyWith(
          status: AiChatbotStatus.success,
          config: config,
          sessions: sessions,
          messages: history.isNotEmpty ? history : state.messages,
          sessionId: resolvedSession,
          errorMessage: '',
        ),
      );

      final prompt = event.initialPrompt?.trim();
      if (prompt != null && prompt.isNotEmpty) {
        add(AiChatbotMessageSent(prompt));
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AiChatbotStatus.error,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onNewChatStarted(
    AiChatbotNewChatStarted event,
    Emitter<AiChatbotState> emit,
  ) async {
    AiChatbotLogger.bloc('AiChatbotNewChatStarted (resetting session)');
    _clearPendingRetry(state.sessionId ?? '');
    final sessions = await getHistoryUseCase.getSessions();
    emit(
      state.copyWith(
        status: AiChatbotStatus.success,
        messages: const [],
        sessions: sessions,
        sessionId: '',
        isSending: false,
        errorMessage: '',
      ),
    );
  }

  Future<void> _onSessionSelected(
    AiChatbotSessionSelected event,
    Emitter<AiChatbotState> emit,
  ) async {
    final sid = event.sessionId.trim();
    if (sid.isEmpty) return;

    AiChatbotLogger.bloc('AiChatbotSessionSelected', {'sessionId': sid});

    emit(
      state.copyWith(
        status: AiChatbotStatus.loading,
        messages: const [],
        sessionId: sid,
        errorMessage: '',
      ),
    );

    final rawHistory = await getHistoryUseCase(sessionId: sid);
    final history = _normalizeHistoryWithRetry(rawHistory, sid);
    final sessions = await getHistoryUseCase.getSessions();

    emit(
      state.copyWith(
        status: AiChatbotStatus.success,
        messages: history,
        sessions: sessions,
        sessionId: sid,
        isSending: false,
      ),
    );
  }

  Future<void> _onSessionDeleted(
    AiChatbotSessionDeleted event,
    Emitter<AiChatbotState> emit,
  ) async {
    final sid = event.sessionId.trim();
    if (sid.isEmpty) return;

    AiChatbotLogger.bloc('AiChatbotSessionDeleted', {'sessionId': sid});
    _clearPendingRetry(sid);

    await clearHistoryUseCase(sessionId: sid);
    final sessions = await getHistoryUseCase.getSessions();
    final isCurrent = state.sessionId == sid;

    emit(
      state.copyWith(
        status: AiChatbotStatus.success,
        sessions: sessions,
        messages: isCurrent ? const [] : state.messages,
        sessionId: isCurrent ? '' : state.sessionId,
      ),
    );
  }

  Future<void> _onMessageSent(
    AiChatbotMessageSent event,
    Emitter<AiChatbotState> emit,
  ) async {
    final text = event.message.trim();
    final audioPath = event.audioPath;
    if ((text.isEmpty && (audioPath == null || audioPath.isEmpty)) ||
        state.isSending) {
      return;
    }

    if (audioPath != null && audioPath.isNotEmpty) {
      _saveVoicePath(audioPath);
    }
    final displayContent = text.isNotEmpty ? text : '🎤 Voice Message';
    final currentSid = state.sessionId ?? '';

    AiChatbotLogger.bloc('AiChatbotMessageSent', {
      'message': displayContent,
      if (audioPath != null) 'audioPath': audioPath,
      'sessionId': currentSid,
    });

    // Remove any existing trailing error bubble or duplicate unanswered user bubble before adding
    final cleanedCurrent = List<AiChatMessageEntity>.from(state.messages);
    while (cleanedCurrent.isNotEmpty && cleanedCurrent.last.isError) {
      cleanedCurrent.removeLast();
    }
    if (cleanedCurrent.isNotEmpty &&
        cleanedCurrent.last.isUser &&
        cleanedCurrent.last.content.trim() == displayContent) {
      cleanedCurrent.removeLast();
    }

    final userMessage = AiChatMessageEntity(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      sessionId: currentSid,
      role: 'user',
      content: displayContent,
      createdAt: DateTime.now(),
      audioPath: audioPath,
    );

    final updatedList = List<AiChatMessageEntity>.from(cleanedCurrent)
      ..add(userMessage);

    emit(
      state.copyWith(
        status: AiChatbotStatus.success,
        messages: updatedList,
        isSending: true,
        errorMessage: '',
      ),
    );

    try {
      final reply = await sendMessageUseCase(
        message: displayContent,
        sessionId: currentSid,
        audioPath: audioPath,
      );

      final activeSid = reply.sessionId.isNotEmpty ? reply.sessionId : currentSid;
      _clearPendingRetry(activeSid);

      AiChatbotLogger.state('Assistant Reply Received', {
        'sessionId': activeSid,
        'contentPreview': reply.content.length > 100
            ? '${reply.content.substring(0, 100)}...'
            : reply.content,
        'attachmentsCount': reply.attachments.length,
        'followUpsCount': reply.suggestedFollowUps.length,
      });

      final withReply = List<AiChatMessageEntity>.from(updatedList)..add(reply);
      final sessions = await getHistoryUseCase.getSessions();

      emit(
        state.copyWith(
          status: AiChatbotStatus.success,
          messages: withReply,
          sessions: sessions,
          sessionId: activeSid,
          isSending: false,
        ),
      );
    } catch (e, st) {
      AiChatbotLogger.error('_onMessageSent', e, st);
      _savePendingRetry(currentSid, displayContent, audioPath);

      final fallbackReply = _buildErrorBubble(
        sessionId: currentSid,
        retryText: displayContent,
        retryAudioPath: audioPath,
      );
      final withFallback = List<AiChatMessageEntity>.from(updatedList)
        ..add(fallbackReply);

      emit(
        state.copyWith(
          status: AiChatbotStatus.success,
          messages: withFallback,
          isSending: false,
        ),
      );
    }
  }

  Future<void> _onRetryRequested(
    AiChatbotRetryRequested event,
    Emitter<AiChatbotState> emit,
  ) async {
    if (state.isSending) return;
    final current = List<AiChatMessageEntity>.from(state.messages);
    final errIdx = current.indexWhere((m) => m.id == event.errorMessageId);
    if (errIdx == -1) return;

    String? promptToRetry = current[errIdx].retryText;
    String? audioToRetry = current[errIdx].retryAudioPath;
    current.removeAt(errIdx);

    while (current.isNotEmpty && current.last.isUser) {
      promptToRetry ??= current.last.content;
      audioToRetry ??= current.last.audioPath;
      current.removeLast();
    }

    emit(state.copyWith(messages: current));

    if ((promptToRetry != null && promptToRetry.trim().isNotEmpty) ||
        (audioToRetry != null && audioToRetry.isNotEmpty)) {
      add(
        AiChatbotMessageSent(
          (promptToRetry ?? '🎤 Voice Message').trim(),
          audioPath: audioToRetry,
        ),
      );
    }
  }

  Future<void> _onHistoryCleared(
    AiChatbotHistoryCleared event,
    Emitter<AiChatbotState> emit,
  ) async {
    AiChatbotLogger.bloc('AiChatbotHistoryCleared (clearing all sessions)');
    _clearPendingRetry(state.sessionId ?? '');
    await clearHistoryUseCase();
    emit(
      state.copyWith(
        status: AiChatbotStatus.success,
        messages: const [],
        sessions: const [],
        sessionId: '',
        isSending: false,
        errorMessage: '',
      ),
    );
  }

  AiChatMessageEntity _buildErrorBubble({
    required String sessionId,
    required String retryText,
    String? retryAudioPath,
  }) {
    return AiChatMessageEntity(
      id: 'err_${DateTime.now().millisecondsSinceEpoch}',
      sessionId: sessionId,
      role: 'assistant',
      content:
          'Sorry, I could not complete your request right now. Please tap Retry to send your message again.',
      createdAt: DateTime.now(),
      isError: true,
      retryText: retryText,
      retryAudioPath: retryAudioPath,
    );
  }

  List<AiChatMessageEntity> _normalizeHistoryWithRetry(
    List<AiChatMessageEntity> items,
    String sessionId,
  ) {
    final voicePaths = _getSavedVoicePaths();
    int voiceIdx = voicePaths.length - 1;
    final withVoices = List<AiChatMessageEntity>.from(items);
    for (int i = withVoices.length - 1; i >= 0 && voiceIdx >= 0; i--) {
      final m = withVoices[i];
      if (m.isUser &&
          m.content.trim() == '🎤 Voice Message' &&
          (m.audioPath == null || m.audioPath!.isEmpty)) {
        withVoices[i] = AiChatMessageEntity(
          id: m.id,
          sessionId: m.sessionId,
          role: m.role,
          content: m.content,
          createdAt: m.createdAt,
          attachments: m.attachments,
          suggestedFollowUps: m.suggestedFollowUps,
          audioPath: voicePaths[voiceIdx--],
        );
      }
    }

    // 1. Collapse consecutive unanswered user messages so duplicates never appear
    final deduplicated = <AiChatMessageEntity>[];
    for (final msg in withVoices) {
      if (deduplicated.isNotEmpty && deduplicated.last.isUser && msg.isUser) {
        deduplicated[deduplicated.length - 1] = msg;
      } else {
        deduplicated.add(msg);
      }
    }

    // 2. If the last message from server is an unanswered user message, attach the Retry bubble
    if (deduplicated.isNotEmpty && deduplicated.last.isUser) {
      final lastUser = deduplicated.last;
      deduplicated.add(
        _buildErrorBubble(
          sessionId: lastUser.sessionId.isNotEmpty ? lastUser.sessionId : sessionId,
          retryText: lastUser.content,
          retryAudioPath: lastUser.audioPath,
        ),
      );
      return deduplicated;
    }

    // 3. Also check Hive for any local pending retry that wasn't saved on server
    final savedRetry = _cacheBox?.get(_retryCacheKey(sessionId)) ??
        _cacheBox?.get(_retryCacheKey(''));
    if (savedRetry is Map) {
      final retryText = (savedRetry['text'] ?? '').toString().trim();
      final retryAudio = savedRetry['audioPath']?.toString();
      if (retryText.isNotEmpty) {
        deduplicated.add(
          AiChatMessageEntity(
            id: 'usr_cached_retry',
            sessionId: sessionId,
            role: 'user',
            content: retryText,
            createdAt: DateTime.now(),
            audioPath: retryAudio,
          ),
        );
        deduplicated.add(
          _buildErrorBubble(
            sessionId: sessionId,
            retryText: retryText,
            retryAudioPath: retryAudio,
          ),
        );
      }
    }

    return deduplicated;
  }
}
