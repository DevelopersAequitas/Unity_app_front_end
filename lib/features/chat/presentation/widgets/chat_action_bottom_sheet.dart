import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/chat_message_entity.dart';
import 'chat_reaction_bar.dart';

class ChatActionBottomSheet extends StatelessWidget {
  final ChatMessageEntity message;
  final VoidCallback onReply;
  final ValueChanged<String>? onReact;
  final VoidCallback? onViewReads;
  final VoidCallback onDeleteForMe;
  final VoidCallback? onDeleteForEveryone;

  const ChatActionBottomSheet({
    super.key,
    required this.message,
    required this.onReply,
    this.onReact,
    this.onViewReads,
    required this.onDeleteForMe,
    this.onDeleteForEveryone,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        minimum: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // WhatsApp-style Floating Reaction Bar
              if (onReact != null) ...[
                ChatReactionBar(
                  currentReaction: message.myReactionEmoji,
                  onSelectEmoji: (emoji) {
                    Navigator.pop(context);
                    onReact!(emoji);
                  },
                ),
                const SizedBox(height: 6),
              ],

              _ActionTile(
                icon: Icons.reply_rounded,
                title: 'Reply',
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                  onReply();
                },
              ),
              if (message.content.isNotEmpty)
                _ActionTile(
                  icon: Icons.copy_rounded,
                  title: 'Copy Text',
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Clipboard.setData(ClipboardData(text: message.content));
                    Navigator.pop(context);
                    AppSnackBar.showSuccess(context, 'Copied to clipboard');
                  },
                ),
            if (onViewReads != null)
              _ActionTile(
                icon: Icons.done_all_rounded,
                title: 'Read by (${message.readCount})',
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(context);
                  onViewReads!();
                },
              ),
            _ActionTile(
              icon: Icons.delete_outline_rounded,
              title: 'Delete for me',
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(context);
                onDeleteForMe();
              },
            ),
            if (message.isMine && onDeleteForEveryone != null)
              _ActionTile(
                icon: Icons.delete_forever_rounded,
                title: 'Delete for everyone',
                textColor: AppColor.primaryPink,
                iconColor: AppColor.primaryPink,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.pop(context);
                  onDeleteForEveryone!();
                },
              ),
          ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(
        icon,
        size: 20,
        color:
            iconColor ??
            (isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
      ),
      title: Text(
        title,
        style: AppTypography.bodyLarge.copyWith(
          color:
              textColor ??
              (isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }
}
