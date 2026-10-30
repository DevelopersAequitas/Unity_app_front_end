import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/ai_chat_option_entity.dart';
import '../../domain/entities/ai_chatbot_config_entity.dart';
import 'ai_chatbot_option_card.dart';

class AiChatbotWelcomeView extends StatelessWidget {
  final AiChatbotConfigEntity config;
  final ValueChanged<AiChatOptionEntity> onOptionSelected;
  final ValueChanged<String> onChipSelected;

  const AiChatbotWelcomeView({
    super.key,
    required this.config,
    required this.onOptionSelected,
    required this.onChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.primaryBlue.withValues(alpha: 0.08),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/pg_genie.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      config.welcomeTitle,
                      style: AppTypography.titleMedium.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                config.welcomeSubtitle,
                style: AppTypography.bodyLarge.copyWith(
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (config.innerOptions.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            config.emptyHistoryTitle,
            style: AppTypography.titleMedium.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            config.emptyHistorySubtitle,
            style: AppTypography.bodySmall.copyWith(
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...config.innerOptions.map(
            (opt) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AiChatbotOptionCard(
                option: opt,
                onTap: () => onOptionSelected(opt),
              ),
            ),
          ),
        ],
        if (config.starterChips.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: config.starterChips.map((chip) {
              return ActionChip(
                onPressed: () => onChipSelected(chip),
                backgroundColor: surface,
                side: BorderSide(color: border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                label: Text(
                  chip,
                  style: AppTypography.bodySmall.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

