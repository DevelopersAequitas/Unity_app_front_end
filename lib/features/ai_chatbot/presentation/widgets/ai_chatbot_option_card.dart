import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/ai_chat_option_entity.dart';

class AiChatbotOptionCard extends StatelessWidget {
  final AiChatOptionEntity option;
  final VoidCallback onTap;

  const AiChatbotOptionCard({
    super.key,
    required this.option,
    required this.onTap,
  });

  IconData _resolveIcon(String name) {
    switch (name.toLowerCase()) {
      case 'users':
      case 'peers':
        return Icons.people_outline;
      case 'zap':
      case 'bolt':
      case 'speed':
        return Icons.bolt_outlined;
      case 'award':
      case 'coins':
      case 'impact':
        return Icons.workspace_premium_outlined;
      case 'calendar':
      case 'events':
        return Icons.calendar_today_outlined;
      case 'circles':
        return Icons.hub_outlined;
      case 'help':
        return Icons.help_outline;
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.primaryBlue.withValues(alpha: 0.08),
                ),
                child: Icon(
                  _resolveIcon(option.iconName),
                  size: 20,
                  color: AppColor.primaryBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyLarge.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (option.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        option.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_outlined,
                size: 20,
                color: textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

