import '../../domain/entities/ai_chat_option_entity.dart';
import '../../domain/entities/ai_chatbot_config_entity.dart';

class AiChatOptionModel {
  final String id;
  final String title;
  final String subtitle;
  final String prompt;
  final String iconName;
  final String? route;

  const AiChatOptionModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.prompt,
    this.iconName = 'sparkles',
    this.route,
  });

  factory AiChatOptionModel.fromJson(Map<String, dynamic> json) {
    final titleVal = AiChatbotConfigModel._normalizePeerTerms(
      (json['title'] ?? json['label'] ?? '').toString().trim(),
    );
    final subtitleVal = AiChatbotConfigModel._normalizePeerTerms(
      (json['subtitle'] ?? json['description'] ?? '').toString().trim(),
    );
    final promptVal = AiChatbotConfigModel._normalizePeerTerms(
      (json['prompt'] ?? json['message'] ?? titleVal).toString().trim(),
    );
    return AiChatOptionModel(
      id: (json['id'] ?? json['slug'] ?? titleVal).toString().trim(),
      title: titleVal,
      subtitle: subtitleVal,
      prompt: promptVal,
      iconName: (json['icon'] ?? json['icon_name'] ?? json['iconName'] ?? 'sparkles')
          .toString()
          .trim(),
      route: json['route']?.toString().trim(),
    );
  }

  AiChatOptionEntity toEntity() {
    return AiChatOptionEntity(
      id: id,
      title: title,
      subtitle: subtitle,
      prompt: prompt,
      iconName: iconName,
      route: (route != null && route!.isNotEmpty) ? route : null,
    );
  }
}

class AiChatbotConfigModel {
  final bool isEnabled;
  final bool showFloatingButton;
  final bool showAppBarIcon;
  final bool showHomeBanner;
  final String buttonTitle;
  final String buttonSubtitle;
  final String botName;
  final String botSubtitle;
  final String? botAvatarUrl;
  final String welcomeTitle;
  final String welcomeSubtitle;
  final String inputPlaceholder;
  final String thinkingText;
  final String clearChatConfirmTitle;
  final String clearChatConfirmSubtitle;
  final String emptyHistoryTitle;
  final String emptyHistorySubtitle;
  final List<AiChatOptionModel> innerOptions;
  final List<String> starterChips;

  const AiChatbotConfigModel({
    this.isEnabled = true,
    this.showFloatingButton = true,
    this.showAppBarIcon = true,
    this.showHomeBanner = false,
    this.buttonTitle = 'PG Genie',
    this.buttonSubtitle = 'Ask anything about Peers Global',
    this.botName = 'PG Genie',
    this.botSubtitle = 'Always here to help you connect & grow',
    this.botAvatarUrl,
    this.welcomeTitle = 'Hello, I am PG Genie! How can I assist you today?',
    this.welcomeSubtitle =
        'Ask about Peers Global guidelines, find peers by category, check upcoming events, or track your impact.',
    this.inputPlaceholder = 'Ask PG Genie anything...',
    this.thinkingText = 'PG Genie is thinking...',
    this.clearChatConfirmTitle = 'Start New Conversation',
    this.clearChatConfirmSubtitle =
        'This will clear your current chat session and start fresh.',
    this.emptyHistoryTitle = 'PG Genie Assistant',
    this.emptyHistorySubtitle =
        'Select any topic below or type a question to begin.',
    this.innerOptions = const [],
    this.starterChips = const [],
  });

  factory AiChatbotConfigModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = json;
    if (data['data'] is Map<String, dynamic>) {
      data = data['data'] as Map<String, dynamic>;
    } else if (data['config'] is Map<String, dynamic>) {
      data = data['config'] as Map<String, dynamic>;
    }

    bool parseBool(dynamic val, bool fallback) {
      if (val == null) return fallback;
      if (val is bool) return val;
      final s = val.toString().toLowerCase().trim();
      if (s == 'true' || s == '1' || s == 'yes') return true;
      if (s == 'false' || s == '0' || s == 'no') return false;
      return fallback;
    }

    String parseStr(dynamic val, String fallback) {
      final s = val?.toString().trim();
      if (s == null || s.isEmpty || s == 'null') return fallback;
      return _normalizePeerTerms(s);
    }

    const defaults = AiChatbotConfigEntity();

    final rawOptions = data['inner_options'] ??
        data['innerOptions'] ??
        data['options'] ??
        data['quick_actions'] ??
        data['quickActions'];
    final List<AiChatOptionModel> parsedOptions = [];
    if (rawOptions is List) {
      for (final item in rawOptions) {
        if (item is Map) {
          final opt = AiChatOptionModel.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (opt.title.isNotEmpty) {
            parsedOptions.add(opt);
          }
        }
      }
    }

    final rawChips = data['starter_chips'] ??
        data['starterChips'] ??
        data['suggested_questions'] ??
        data['suggestedQuestions'] ??
        data['chips'];
    final List<String> parsedChips = [];
    if (rawChips is List) {
      for (final item in rawChips) {
        final s = item?.toString().trim() ?? '';
        if (s.isNotEmpty) parsedChips.add(s);
      }
    }

    final avatarRaw = (data['bot_avatar_url'] ??
            data['botAvatarUrl'] ??
            data['avatar_url'] ??
            data['avatar'])
        ?.toString()
        .trim();

    return AiChatbotConfigModel(
      isEnabled: parseBool(
        data['is_enabled'] ?? data['isEnabled'] ?? data['is_active'] ?? data['isActive'],
        defaults.isEnabled,
      ),
      showFloatingButton: parseBool(
        data['show_floating_button'] ??
            data['showFloatingButton'] ??
            data['show_fab'] ??
            data['show_button'],
        defaults.showFloatingButton,
      ),
      showAppBarIcon: parseBool(
        data['show_app_bar_icon'] ??
            data['showAppBarIcon'] ??
            data['show_header_icon'],
        defaults.showAppBarIcon,
      ),
      showHomeBanner: parseBool(
        data['show_home_banner'] ?? data['showHomeBanner'],
        defaults.showHomeBanner,
      ),
      buttonTitle: parseStr(
        data['button_title'] ??
            data['buttonTitle'] ??
            data['btn_title'] ??
            data['fab_title'],
        defaults.buttonTitle,
      ),
      buttonSubtitle: parseStr(
        data['button_subtitle'] ??
            data['buttonSubtitle'] ??
            data['btn_subtitle'] ??
            data['fab_subtitle'],
        defaults.buttonSubtitle,
      ),
      botName: parseStr(
        data['bot_name'] ?? data['botName'] ?? data['title'] ?? data['name'],
        defaults.botName,
      ),
      botSubtitle: parseStr(
        data['bot_subtitle'] ??
            data['botSubtitle'] ??
            data['subtitle'] ??
            data['tagline'],
        defaults.botSubtitle,
      ),
      botAvatarUrl:
          (avatarRaw != null && avatarRaw.isNotEmpty && avatarRaw != 'null')
              ? avatarRaw
              : null,
      welcomeTitle: parseStr(
        data['welcome_title'] ??
            data['welcomeTitle'] ??
            data['greeting_title'],
        defaults.welcomeTitle,
      ),
      welcomeSubtitle: parseStr(
        data['welcome_subtitle'] ??
            data['welcomeSubtitle'] ??
            data['welcome_message'] ??
            data['greeting_subtitle'],
        defaults.welcomeSubtitle,
      ),
      inputPlaceholder: parseStr(
        data['input_placeholder'] ??
            data['inputPlaceholder'] ??
            data['placeholder'],
        defaults.inputPlaceholder,
      ),
      thinkingText: parseStr(
        data['thinking_text'] ?? data['thinkingText'] ?? data['loading_text'],
        defaults.thinkingText,
      ),
      clearChatConfirmTitle: parseStr(
        data['clear_chat_confirm_title'] ?? data['clearChatConfirmTitle'],
        defaults.clearChatConfirmTitle,
      ),
      clearChatConfirmSubtitle: parseStr(
        data['clear_chat_confirm_subtitle'] ?? data['clearChatConfirmSubtitle'],
        defaults.clearChatConfirmSubtitle,
      ),
      emptyHistoryTitle: parseStr(
        data['empty_history_title'] ?? data['emptyHistoryTitle'],
        defaults.emptyHistoryTitle,
      ),
      emptyHistorySubtitle: parseStr(
        data['empty_history_subtitle'] ?? data['emptyHistorySubtitle'],
        defaults.emptyHistorySubtitle,
      ),
      innerOptions: parsedOptions,
      starterChips: parsedChips,
    );
  }

  static String _normalizePeerTerms(String input) {
    if (input.isEmpty) return input;
    return input
        .replaceAll(
          RegExp(r'\bPeers\s*&\s*Members\b', caseSensitive: false),
          'Peers',
        )
        .replaceAll(
          RegExp(r'\bPeers\s+Global\s+networking\b', caseSensitive: false),
          'Peers Global',
        )
        .replaceAllMapped(RegExp(r'\b[Nn]etworking\b'), (m) {
          final w = m.group(0)!;
          return w[0] == 'N' ? 'Connections' : 'connections';
        })
        .replaceAllMapped(RegExp(r'\b[Mm]embers\b'), (m) {
          final w = m.group(0)!;
          return w[0] == 'M' ? 'Peers' : 'peers';
        })
        .replaceAllMapped(RegExp(r'\b[Mm]ember\b'), (m) {
          final w = m.group(0)!;
          return w[0] == 'M' ? 'Peer' : 'peer';
        });
  }

  AiChatbotConfigEntity toEntity() {
    const defaults = AiChatbotConfigEntity();
    return AiChatbotConfigEntity(
      isEnabled: isEnabled,
      showFloatingButton: showFloatingButton,
      showAppBarIcon: showAppBarIcon,
      showHomeBanner: showHomeBanner,
      buttonTitle: buttonTitle,
      buttonSubtitle: buttonSubtitle,
      botName: botName,
      botSubtitle: botSubtitle,
      botAvatarUrl: botAvatarUrl,
      welcomeTitle: welcomeTitle,
      welcomeSubtitle: welcomeSubtitle,
      inputPlaceholder: inputPlaceholder,
      thinkingText: thinkingText,
      clearChatConfirmTitle: clearChatConfirmTitle,
      clearChatConfirmSubtitle: clearChatConfirmSubtitle,
      emptyHistoryTitle: emptyHistoryTitle,
      emptyHistorySubtitle: emptyHistorySubtitle,
      innerOptions: innerOptions.isNotEmpty
          ? innerOptions.map((e) => e.toEntity()).toList()
          : defaults.innerOptions,
      starterChips:
          starterChips.isNotEmpty ? starterChips : defaults.starterChips,
    );
  }
}

