import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/ai_chatbot_config_entity.dart';

class AiChatbotAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AiChatbotConfigEntity config;
  final VoidCallback onBackTap;
  final VoidCallback onNewChatTap;
  final VoidCallback onHistoryTap;

  const AiChatbotAppBar({
    super.key,
    required this.config,
    required this.onBackTap,
    required this.onNewChatTap,
    required this.onHistoryTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightBackground;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return AppBar(
      backgroundColor: bgColor,
      surfaceTintColor: AppColor.transparent,
      shadowColor: AppColor.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: borderColor),
      ),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _buildIconBtn(Icons.chevron_left_outlined, 24, textPrimary, Alignment.centerLeft, onBackTap),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.primaryBlue.withValues(alpha: 0.1),
                border: Border.all(color: borderColor),
              ),
              child: ClipOval(
                child: (config.botAvatarUrl != null && config.botAvatarUrl!.isNotEmpty)
                    ? Image.network(
                        config.botAvatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Image.asset('assets/images/pg_genie.png'),
                      )
                    : Image.asset('assets/images/pg_genie.png'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    config.botName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    config.botSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: textSecondary),
                  ),
                ],
              ),
            ),
            _buildIconBtn(Icons.history_outlined, 20, textSecondary, Alignment.center, onHistoryTap),
            _buildIconBtn(Icons.add_comment_outlined, 20, AppColor.primaryBlue, Alignment.centerRight, onNewChatTap),
          ],
        ),
      ),
    );
  }

  Widget _buildIconBtn(
    IconData icon,
    double size,
    Color color,
    Alignment alignment,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Align(
          alignment: alignment,
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }
}
