import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/ai_chatbot_bloc.dart';
import '../bloc/ai_chatbot_event.dart';

class PgGenieIntroLauncher {
  PgGenieIntroLauncher._();

  static void open(BuildContext context, {String? initialPrompt}) {
    context.read<AiChatbotBloc>().add(const AiChatbotConfigRefreshed());
    Navigator.of(context).pushNamed(
      AppRoutes.aiChatbot,
      arguments: initialPrompt,
    );
  }
}
