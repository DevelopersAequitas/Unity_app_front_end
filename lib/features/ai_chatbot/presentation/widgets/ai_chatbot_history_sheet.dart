import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/ai_chatbot_bloc.dart';
import '../bloc/ai_chatbot_event.dart';
import '../bloc/ai_chatbot_state.dart';
import 'ai_chat_session_tile.dart';

class AiChatbotHistorySheet extends StatelessWidget {
  const AiChatbotHistorySheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColor.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<AiChatbotBloc>(),
        child: const AiChatbotHistorySheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final bloc = context.read<AiChatbotBloc>();

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.72),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(color: borderColor),
      ),
      child: SafeArea(
        child: BlocBuilder<AiChatbotBloc, AiChatbotState>(
          builder: (context, state) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(color: borderColor, borderRadius: BorderRadius.circular(4)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Chat History',
                        style: AppTypography.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.w500),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        bloc.add(const AiChatbotNewChatStarted());
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        '+ New Chat',
                        style: AppTypography.bodySmall.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w500),
                      ),
                    ),
                    if (state.sessions.isNotEmpty) ...[
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () {
                          bloc.add(const AiChatbotHistoryCleared());
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Clear All',
                          style: AppTypography.bodySmall.copyWith(color: AppColor.error, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(height: 1, color: borderColor),
              if (state.sessions.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('No previous chat sessions yet.', style: AppTypography.bodyMedium.copyWith(color: textSecondary)),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.sessions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => AiChatSessionTile(
                      session: state.sessions[i],
                      isActive: state.sessions[i].sessionId == state.sessionId,
                      onTap: () {
                        bloc.add(AiChatbotSessionSelected(state.sessions[i].sessionId));
                        Navigator.of(context).pop();
                      },
                      onDelete: () => bloc.add(AiChatbotSessionDeleted(state.sessions[i].sessionId)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
