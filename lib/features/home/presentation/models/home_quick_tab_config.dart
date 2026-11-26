import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';

class HomeQuickTabItem {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final String? route;
  final String? imageAsset;
  final Object? arguments;
  final bool isLocked;

  const HomeQuickTabItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    this.route,
    this.imageAsset,
    this.arguments,
    this.isLocked = false,
  });
}

class HomeQuickMainTab {
  final String id;
  final String title;
  final IconData icon;
  final Color accentColor;
  final String? badge;
  final List<HomeQuickTabItem> items;

  const HomeQuickMainTab({
    required this.id,
    required this.title,
    required this.icon,
    required this.accentColor,
    this.badge,
    required this.items,
  });
}

class HomeQuickTabConfig {
  const HomeQuickTabConfig._();

  static const List<HomeQuickMainTab> tabs = [
    HomeQuickMainTab(
      id: 'act',
      title: 'ACT',
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFFE11D48),
      badge: 'Daily',
      items: [
        HomeQuickTabItem(
          id: 'referrals',
          title: 'Referral',
          icon: Icons.person_pin_circle_rounded,
          color: Color(0xFF2563EB),
          imageAsset: 'assets/icons-svg/referral_2d.svg',
          route: AppRoutes.referrals,
        ),
        HomeQuickTabItem(
          id: 'business_deals',
          title: 'Business Deal',
          icon: Icons.business_center_rounded,
          color: Color(0xFF059669),
          imageAsset: 'assets/icons-svg/business_deal_2d.svg',
          route: AppRoutes.businessDeals,
        ),
        HomeQuickTabItem(
          id: 'p2p_meeting',
          title: 'P2P Meeting',
          icon: Icons.groups_rounded,
          color: Color(0xFF7C3AED),
          imageAsset: 'assets/icons-svg/p2p_meeting_2d.svg',
          route: AppRoutes.p2pMeetings,
        ),
        HomeQuickTabItem(
          id: 'add_impact',
          title: 'Add Impact',
          icon: Icons.volunteer_activism_rounded,
          color: Color(0xFFF43F5E),
          imageAsset: 'assets/icons-svg/life_impact_2d.svg',
          route: AppRoutes.lifeImpact,
        ),
        HomeQuickTabItem(
          id: 'testimonials',
          title: 'Testimonial',
          icon: Icons.thumb_up_rounded,
          color: Color(0xFFD97706),
          imageAsset: 'assets/icons-svg/testimonial_2d.svg',
          route: AppRoutes.testimonials,
        ),
        HomeQuickTabItem(
          id: 'register_visitor',
          title: 'Register Visitor',
          icon: Icons.person_add_rounded,
          color: Color(0xFF10B981),
          imageAsset: 'assets/icons-svg/register_visitor_2d.svg',
          route: AppRoutes.registerVisitor,
        ),
        HomeQuickTabItem(
          id: 'gratitude_script',
          title: 'Gratitude Script',
          icon: Icons.rate_review_rounded,
          color: Color(0xFF8B5CF6),
          imageAsset: 'assets/icons-svg/gratitude_script_2d.svg',
          route: AppRoutes.gratitudeScript,
        ),
        HomeQuickTabItem(
          id: 'recommend_peer',
          title: 'Recommend a Peer',
          icon: Icons.person_add_alt_1_rounded,
          color: Color(0xFFEC4899),
          imageAsset: 'assets/icons-svg/recommend_peer_2d.svg',
          route: AppRoutes.recommendPeer,
        ),
      ],
    ),
    HomeQuickMainTab(
      id: 'leaderboard',
      title: 'Leaders',
      icon: Icons.emoji_events_rounded,
      accentColor: Color(0xFFF59E0B),
      badge: 'Rank',
      items: [
        HomeQuickTabItem(
          id: 'top_community_builders',
          title: 'Top Community Builders',
          icon: Icons.emoji_events_rounded,
          color: Color(0xFFF59E0B),
          imageAsset: 'assets/icons-svg/community_builders_2d.svg',
          route: AppRoutes.topCommunityBuilders,
        ),
        HomeQuickTabItem(
          id: 'top_impact_creators',
          title: 'Top Impact Creators',
          icon: Icons.volunteer_activism_rounded,
          color: Color(0xFFF43F5E),
          imageAsset: 'assets/icons-svg/life_impact_2d.svg',
          route: AppRoutes.impactLeaderboard,
        ),
        HomeQuickTabItem(
          id: 'highest_givers',
          title: 'Highest Givers',
          icon: Icons.card_giftcard_rounded,
          color: Color(0xFF10B981),
          imageAsset: 'assets/icons-svg/highest_givers_2d.svg',
          route: AppRoutes.referrals,
          arguments: 'leaderboard',
        ),
        HomeQuickTabItem(
          id: 'top_contributors',
          title: 'Top Contributors',
          icon: Icons.workspace_premium_rounded,
          color: Color(0xFF8B5CF6),
          imageAsset: 'assets/icons-svg/top_contributors_2d.svg',
          route: AppRoutes.leaderboard,
        ),
        HomeQuickTabItem(
          id: 'impact_score',
          title: 'My Life Impact Score',
          icon: Icons.speed_rounded,
          color: Color(0xFF0284C7),
          imageAsset: 'assets/icons-svg/impact_score_2d.svg',
          route: AppRoutes.impactScore,
        ),
        HomeQuickTabItem(
          id: 'badges',
          title: 'My Badges',
          icon: Icons.stars_rounded,
          color: Color(0xFFF59E0B),
          imageAsset: 'assets/icons-svg/badges_2d.svg',
          route: AppRoutes.badges,
        ),
        HomeQuickTabItem(
          id: 'coins_wallet',
          title: 'My Coins',
          icon: Icons.account_balance_wallet_rounded,
          color: Color(0xFF10B981),
          imageAsset: 'assets/icons-svg/coins_stack_2d.svg',
          route: AppRoutes.coins,
        ),
        HomeQuickTabItem(
          id: 'claim_coins',
          title: 'Claim Coins',
          icon: Icons.monetization_on_rounded,
          color: Color(0xFFF59E0B),
          imageAsset: 'assets/icons-svg/coins_stack_2d.svg',
          route: AppRoutes.claimCoins,
        ),
      ],
    ),
    HomeQuickMainTab(
      id: 'grow',
      title: 'GROW',
      icon: Icons.trending_up_rounded,
      accentColor: Color(0xFF059669),
      badge: 'Lead',
      items: [
        HomeQuickTabItem(
          id: 'leadership_role',
          title: 'Leadership Role',
          icon: Icons.co_present_rounded,
          color: Color(0xFF9333EA),
          imageAsset: 'assets/icons-svg/leadership_role_2d.svg',
          route: AppRoutes.leadershipRole,
        ),
        HomeQuickTabItem(
          id: 'become_mentor',
          title: 'Become a Mentor',
          icon: Icons.workspace_premium_rounded,
          color: Color(0xFF059669),
          imageAsset: 'assets/icons-svg/become_mentor_2d.svg',
          route: AppRoutes.becomeMentor,
        ),
        HomeQuickTabItem(
          id: 'become_speaker',
          title: 'Become a Speaker',
          icon: Icons.mic_rounded,
          color: Color(0xFFEA580C),
          imageAsset: 'assets/icons-svg/become_speaker_2d.svg',
          route: AppRoutes.becomeSpeaker,
        ),
        HomeQuickTabItem(
          id: 'last_month_activity',
          title: 'Last Month Activity',
          icon: Icons.history_edu_rounded,
          color: Color(0xFF0284C7),
          imageAsset: 'assets/icons-svg/last_month_activity_2d.svg',
          route: AppRoutes.lastMonthActivity,
        ),
        HomeQuickTabItem(
          id: 'peers_qr',
          title: 'Peers QR',
          icon: Icons.qr_code_scanner_rounded,
          color: Color(0xFF0284C7),
          imageAsset: 'assets/icons-svg/peers_qr_2d.svg',
          route: AppRoutes.qrCode,
        ),
        HomeQuickTabItem(
          id: 'invite_friends',
          title: 'Invite Friends',
          icon: Icons.group_add_rounded,
          color: Color(0xFF2563EB),
          imageAsset: 'assets/icons-svg/invite_friends_2d.svg',
          route: AppRoutes.myNetwork,
        ),
        HomeQuickTabItem(
          id: 'vyapaar_jagat_story',
          title: 'Vyapaar Jagat Story',
          icon: Icons.auto_stories_rounded,
          color: Color(0xFF0284C7),
          imageAsset: 'assets/icons-svg/vyapaar_story_2d.svg',
          route: AppRoutes.vyapaarJagatStory,
        ),
        HomeQuickTabItem(
          id: 'become_brand_partner',
          title: 'Become a Brand Partner',
          icon: Icons.handshake_rounded,
          color: Color(0xFF2563EB),
          imageAsset: 'assets/icons-svg/brand_partner_2d.svg',
          route: AppRoutes.becomeBrandPartner,
        ),
        HomeQuickTabItem(
          id: 'partner_with_us',
          title: 'Partner with Us',
          icon: Icons.handshake_rounded,
          color: Color(0xFF2563EB),
          imageAsset: 'assets/icons-svg/partner_with_us_2d.svg',
          route: AppRoutes.partnerWithUs,
        ),
      ],
    ),
    HomeQuickMainTab(
      id: 'events',
      title: 'EVENTS',
      icon: Icons.event_available_rounded,
      accentColor: Color(0xFF3B82F6),
      badge: 'Live',
      items: [
        HomeQuickTabItem(
          id: 'speed_networking',
          title: 'Speed Collaboration',
          icon: Icons.bolt_rounded,
          color: Color(0xFF6366F1),
          imageAsset: 'assets/icons-svg/speed_networking_2d.svg',
          route: AppRoutes.speedNetworkingLobby,
        ),
        HomeQuickTabItem(
          id: 'events',
          title: 'Events',
          icon: Icons.event_available_rounded,
          color: Color(0xFFE11D48),
          imageAsset: 'assets/icons-svg/events_2d.svg',
          route: AppRoutes.events,
        ),
        HomeQuickTabItem(
          id: 'my_events',
          title: 'My Events',
          icon: Icons.confirmation_number_rounded,
          color: Color(0xFF10B981),
          imageAsset: 'assets/icons-svg/my_events_2d.svg',
          route: AppRoutes.myEvents,
        ),
        HomeQuickTabItem(
          id: 'meeting_schedule',
          title: 'P2P Meeting',
          icon: Icons.calendar_month_rounded,
          color: Color(0xFF7C3AED),
          imageAsset: 'assets/icons-svg/p2p_meeting_2d.svg',
          route: AppRoutes.p2pMeetings,
        ),
        HomeQuickTabItem(
          id: 'circulars',
          title: 'Circulars',
          icon: Icons.campaign_rounded,
          color: Color(0xFFE11D48),
          imageAsset: 'assets/icons-svg/circulars_2d.svg',
          route: AppRoutes.circulars,
        ),
        HomeQuickTabItem(
          id: 'gallery',
          title: 'Gallery',
          icon: Icons.photo_library_rounded,
          color: Color(0xFF3B82F6),
          imageAsset: 'assets/icons-svg/gallery_2d.svg',
        ),
        HomeQuickTabItem(
          id: 'entrepreneur_certificate',
          title: 'Entrepreneur Certification',
          icon: Icons.military_tech_rounded,
          color: Color(0xFFD97706),
          imageAsset: 'assets/icons-svg/entrepreneur_cert_2d.svg',
          route: AppRoutes.entrepreneurCertificate,
        ),
        HomeQuickTabItem(
          id: 'leadership_certificate',
          title: 'Leadership Certification',
          icon: Icons.verified_rounded,
          color: Color(0xFF7C3AED),
          imageAsset: 'assets/icons-svg/leadership_cert_2d.svg',
          route: AppRoutes.leadershipCertificate,
        ),
      ],
    ),
  ];
}
