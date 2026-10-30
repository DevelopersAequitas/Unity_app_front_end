import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/ai_chat_attachment_entity.dart';
import '../../domain/entities/ai_chat_message_entity.dart';
import 'ai_chat_formatted_text.dart';
import 'ai_chat_voice_player.dart';
import 'ai_chatbot_attachment_list.dart';

class AiChatbotMessageBubble extends StatelessWidget {
  final AiChatMessageEntity message;
  final bool showFollowUps;
  final ValueChanged<String> onFollowUpTap;
  final ValueChanged<AiChatAttachmentItemEntity> onAttachmentTap;
  final VoidCallback? onRetryTap;

  const AiChatbotMessageBubble({
    super.key,
    required this.message,
    this.showFollowUps = false,
    required this.onFollowUpTap,
    required this.onAttachmentTap,
    this.onRetryTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUser = message.isUser;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final hasAudio = (message.audioPath != null && message.audioPath!.isNotEmpty) ||
        message.content.trim() == '🎤 Voice Message';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUser ? AppColor.primaryBlue : surface,
              borderRadius: BorderRadius.circular(12),
              border: isUser
                  ? null
                  : Border.all(
                      color: message.isError ? AppColor.error.withValues(alpha: 0.4) : border,
                    ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasAudio)
                  AiChatVoicePlayer(audioSource: message.audioPath, isUser: isUser)
                else
                  AiChatFormattedText(
                    text: message.content,
                    textColor: isUser ? AppColor.white : textPrimary,
                    attachments: message.attachments,
                    onItemTap: isUser ? null : onAttachmentTap,
                  ),
                if (message.isError && onRetryTap != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: OutlinedButton.icon(
                      onPressed: onRetryTap,
                      icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColor.primaryBlue),
                      label: Text(
                        'Retry',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColor.primaryBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColor.primaryBlue),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
                if (!isUser && message.attachments.isNotEmpty)
                  AiChatbotAttachmentList(
                    attachments: message.attachments,
                    onItemTap: onAttachmentTap,
                  ),
              ],
            ),
          ),
          if (!isUser && !message.isError && showFollowUps && message.suggestedFollowUps.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: message.suggestedFollowUps.map((chip) {
                final cleanChip = AiChatFormattedText.normalizePeerTerms(chip);
                return ActionChip(
                  onPressed: () => onFollowUpTap(cleanChip),
                  backgroundColor: surface,
                  side: BorderSide(color: border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  label: Text(
                    cleanChip,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColor.primaryBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
