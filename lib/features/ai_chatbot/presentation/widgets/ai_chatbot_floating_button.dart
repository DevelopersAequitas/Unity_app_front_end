import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/ai_chatbot_bloc.dart';
import '../bloc/ai_chatbot_event.dart';
import '../bloc/ai_chatbot_state.dart';
import 'pg_genie_intro_launcher.dart';

class AiChatbotFloatingButton extends StatefulWidget {
  final bool isProfileScreen;

  const AiChatbotFloatingButton({
    super.key,
    this.isProfileScreen = false,
  });

  @override
  State<AiChatbotFloatingButton> createState() =>
      _AiChatbotFloatingButtonState();
}

class _AiChatbotFloatingButtonState extends State<AiChatbotFloatingButton>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AiChatbotBloc>().add(const AiChatbotConfigRefreshed());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AiChatbotBloc>().add(const AiChatbotConfigRefreshed());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AiChatbotBloc, AiChatbotState>(
      buildWhen: (prev, curr) => prev.config != curr.config,
      builder: (context, state) {
        final config = state.config;
        final isVisible = widget.isProfileScreen
            ? (config.showAppBarIcon || config.showFloatingButton)
            : config.showFloatingButton;
        if (!config.isEnabled || !isVisible) {
          return const SizedBox.shrink();
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
        final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
        final textPrimary =
            isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

        return Material(
          color: surface,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: () => PgGenieIntroLauncher.open(context),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/pg_genie.png',
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    config.buttonTitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
