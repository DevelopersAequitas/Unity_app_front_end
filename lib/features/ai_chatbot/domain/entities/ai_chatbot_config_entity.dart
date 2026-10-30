import 'package:equatable/equatable.dart';
import 'ai_chat_option_entity.dart';

class AiChatbotConfigEntity extends Equatable {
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
  final List<AiChatOptionEntity> innerOptions;
  final List<String> starterChips;

  const AiChatbotConfigEntity({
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
    this.innerOptions = const [
      AiChatOptionEntity(
        id: 'find_peers',
        title: 'Find Peers',
        subtitle: 'Search peers by business category or city',
        prompt: 'Help me find peers in my city or business category',
        iconName: 'users',
      ),
      AiChatOptionEntity(
        id: 'speed_networking',
        title: 'Live Peer Sessions',
        subtitle: 'Check active sessions, rules & rewards',
        prompt: 'How do live peer sessions work and when is the next session?',
        iconName: 'zap',
      ),
      AiChatOptionEntity(
        id: 'referrals_impact',
        title: 'Referrals & Coins',
        subtitle: 'Learn how to earn coins and Lives Impacted',
        prompt: 'How do I earn Coins and increase my Lives Impacted score?',
        iconName: 'award',
      ),
      AiChatOptionEntity(
        id: 'circles_events',
        title: 'Circles & Upcoming Events',
        subtitle: 'Explore Unity Circles and scheduled meetings',
        prompt: 'Show me upcoming events and how Unity Circles work',
        iconName: 'calendar',
      ),
    ],
    this.starterChips = const [
      'What is Peers Global?',
      'How to earn Coins?',
      'Upcoming events near me',
      'How to schedule a P2P meeting?',
    ],
  });

  @override
  List<Object?> get props => [
        isEnabled,
        showFloatingButton,
        showAppBarIcon,
        showHomeBanner,
        buttonTitle,
        buttonSubtitle,
        botName,
        botSubtitle,
        botAvatarUrl,
        welcomeTitle,
        welcomeSubtitle,
        inputPlaceholder,
        thinkingText,
        clearChatConfirmTitle,
        clearChatConfirmSubtitle,
        emptyHistoryTitle,
        emptyHistorySubtitle,
        innerOptions,
        starterChips,
      ];
}

