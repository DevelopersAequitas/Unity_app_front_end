import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/ai_chat_attachment_entity.dart';
import '../../domain/entities/ai_chat_option_entity.dart';
import '../bloc/ai_chatbot_bloc.dart';
import '../bloc/ai_chatbot_event.dart';
import '../bloc/ai_chatbot_state.dart';
import '../widgets/ai_chatbot_app_bar.dart';
import '../widgets/ai_chatbot_history_sheet.dart';
import '../widgets/ai_chatbot_input_bar.dart';
import '../widgets/ai_chatbot_message_bubble.dart';
import '../widgets/ai_chatbot_skeleton.dart';
import '../widgets/ai_chatbot_welcome_view.dart';

class AiChatbotScreen extends StatefulWidget {
  final String? initialPrompt;

  const AiChatbotScreen({super.key, this.initialPrompt});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _hasInitialScrolled = false;

  @override
  void initState() {
    super.initState();
    context.read<AiChatbotBloc>().add(
          AiChatbotInitialized(forceRefresh: true, initialPrompt: widget.initialPrompt),
        );
    _scrollToBottom(jump: true);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(maxExtent);
      } else {
        _scrollController.animateTo(
          maxExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      }
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!mounted || !_scrollController.hasClients) return;
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      });
    });
  }

  void _sendText(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    context.read<AiChatbotBloc>().add(AiChatbotMessageSent(text));
    _scrollToBottom();
  }

  void _sendVoice(String audioPath) {
    context.read<AiChatbotBloc>().add(AiChatbotMessageSent('🎤 Voice Message', audioPath: audioPath));
    _scrollToBottom();
  }

  void _handleOptionTap(AiChatOptionEntity option) {
    if (option.route != null && option.route!.isNotEmpty) {
      Navigator.of(context).pushNamed(option.route!);
      return;
    }
    _sendText(option.prompt);
  }

  String _extractPeerSearchName(String raw) {
    final cleaned = raw
        .replaceFirst(RegExp(r'^(?:View|Open|See|Check)\s+', caseSensitive: false), '')
        .replaceFirst(RegExp(r"['’]s\s+Profile$", caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s+Profile$', caseSensitive: false), '')
        .trim();
    final lower = cleaned.toLowerCase();
    return (lower.isEmpty || lower.contains('explore') || lower == 'peers' || lower == 'all peers')
        ? ''
        : cleaned;
  }

  void _handleAttachmentTap(AiChatAttachmentItemEntity item) {
    final cleanId = (item.id.startsWith('act_') || item.id.startsWith('nav_')) ? '' : item.id;
    final route = item.route == AppRoutes.openAsks ? AppRoutes.postAsk : item.route;
    if (route == AppRoutes.peerProfile || route == AppRoutes.peers || route == null || route.isEmpty) {
      final paramQuery = item.routeParams?['searchQuery']?.toString().trim() ?? '';
      final peerQuery = paramQuery.isNotEmpty ? paramQuery : _extractPeerSearchName(item.title);
      Navigator.of(context).pushNamed(
        AppRoutes.peers,
        arguments: {'initialTabIndex': 0, if (peerQuery.isNotEmpty) 'searchQuery': peerQuery},
      );
      return;
    }
    if (route == AppRoutes.eventDetail && cleanId.isNotEmpty) {
      Navigator.of(context).pushNamed(AppRoutes.eventDetail, arguments: item.routeParams ?? {'event_id': cleanId, 'title': item.title});
      return;
    }
    if (route == AppRoutes.events) {
      Navigator.of(context).pushNamed(AppRoutes.events, arguments: {'filter': 'upcoming'});
      return;
    }
    Navigator.of(context).pushNamed(
      route,
      arguments: item.routeParams ?? (route == AppRoutes.circleDetails && cleanId.isNotEmpty ? cleanId : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocConsumer<AiChatbotBloc, AiChatbotState>(
      listenWhen: (p, c) =>
          p.status != c.status || p.sessionId != c.sessionId || p.messages.length != c.messages.length || p.isSending != c.isSending,
      listener: (_, c) => _scrollToBottom(jump: c.messages.length > 1 && !c.isSending),
      builder: (context, state) {
        return Scaffold(
          backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg,
          appBar: AiChatbotAppBar(
            config: state.config,
            onBackTap: () => Navigator.of(context).pop(),
            onNewChatTap: () => context.read<AiChatbotBloc>().add(const AiChatbotNewChatStarted()),
            onHistoryTap: () => AiChatbotHistorySheet.show(context),
          ),
          body: ResponsiveContainer(
            child: Column(
              children: [
                Expanded(child: _buildBody(state)),
                AiChatbotInputBar(
                  controller: _inputController,
                  placeholder: state.config.inputPlaceholder,
                  isSending: state.isSending,
                  onSend: () => _sendText(_inputController.text),
                  onSendVoice: _sendVoice,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(AiChatbotState state) {
    if (state.status == AiChatbotStatus.initial || (state.status == AiChatbotStatus.loading && state.messages.isEmpty)) {
      return Padding(padding: const EdgeInsets.all(16), child: AiChatbotSkeleton(thinkingText: state.config.thinkingText));
    }
    if (state.status == AiChatbotStatus.error && state.messages.isEmpty) {
      return AppErrorView(
        title: state.config.botName,
        message: state.errorMessage,
        onRetry: () => context.read<AiChatbotBloc>().add(const AiChatbotInitialized(forceRefresh: true)),
        screenName: 'AiChatbot',
      );
    }
    if (state.messages.isEmpty) {
      return AiChatbotWelcomeView(config: state.config, onOptionSelected: _handleOptionTap, onChipSelected: _sendText);
    }
    if (!_hasInitialScrolled) {
      _hasInitialScrolled = true;
      _scrollToBottom(jump: true);
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: state.messages.length + (state.isSending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.messages.length) return AiChatbotSkeleton(thinkingText: state.config.thinkingText);
        final msg = state.messages[index];
        return AiChatbotMessageBubble(
          message: msg,
          showFollowUps: index == state.messages.length - 1 && !state.isSending,
          onFollowUpTap: _sendText,
          onAttachmentTap: _handleAttachmentTap,
          onRetryTap: msg.isError ? () => context.read<AiChatbotBloc>().add(AiChatbotRetryRequested(msg.id)) : null,
        );
      },
    );
  }
}
