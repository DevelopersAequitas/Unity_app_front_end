import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/ai_chatbot_bloc.dart';
import '../bloc/ai_chatbot_state.dart';
import 'pg_genie_intro_launcher.dart';

class AiChatbotHomeBanner extends StatelessWidget {
  const AiChatbotHomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AiChatbotBloc, AiChatbotState>(
      buildWhen: (prev, curr) => prev.config != curr.config,
      builder: (context, state) {
        final config = state.config;
        if (!config.isEnabled || !config.showHomeBanner) {
          return const SizedBox.shrink();
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
        final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
        final textPrimary =
            isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
        final textSecondary =
            isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

        return Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          child: Material(
            color: surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => PgGenieIntroLauncher.open(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Row(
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            config.buttonTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            config.buttonSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_outlined,
                      size: 20,
                      color: AppColor.primaryBlue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
