import 'ai_chat_message_model.dart';

class AiChatActionEnricher {
  AiChatActionEnricher._();

  static String? resolveRouteFromAction(String action, String idVal) {
    final a = action.toLowerCase().trim();
    if (a.isEmpty) return null;
    if (a == '/open-asks') return '/post-ask';
    if (a.startsWith('/')) return a;
    if (a.contains('add_p2p') || a.contains('schedule_p2p') || a.contains('log_p2p')) {
      return '/add-p2p-meeting';
    }
    if (a.contains('p2p') || a.contains('meeting')) return '/p2p-meetings';
    if (a.contains('event')) {
      return idVal.isNotEmpty ? '/event-detail' : '/events';
    }
    if (a.contains('peer') || a.contains('member')) {
      return idVal.isNotEmpty ? '/peer-profile' : '/peers';
    }
    if (a.contains('speed')) return '/speed-networking';
    if (a.contains('circle')) return '/circles';
    if (a.contains('add_referral')) return '/add-referral';
    if (a.contains('referral') || a.contains('invite')) return '/referrals';
    if (a.contains('claim_coin')) return '/claim-your-coin';
    if (a.contains('coin')) return '/coins';
    if (a.contains('impact')) return '/life-impact';
    if (a.contains('add_deal') || a.contains('log_deal')) return '/add-business-deal';
    if (a.contains('deal')) return '/business-deals';
    if (a.contains('add_testimonial')) return '/add-testimonial';
    if (a.contains('testimonial')) return '/testimonials';
    if (a.contains('post_ask') || a.contains('create_ask')) return '/post-ask';
    if (a.contains('ask') || a.contains('requirement') || a.contains('collab')) {
      return '/post-ask';
    }
    if (a.contains('support') || a.contains('ticket') || a.contains('help')) {
      return '/submit-ticket';
    }
    if (a.contains('store') || a.contains('shop')) return '/store';
    if (a.contains('leaderboard')) return '/leaderboard';
    if (a.contains('profile')) return '/profile';
    return null;
  }

  static List<AiChatAttachmentModel> enrichAttachments({
    required String content,
    required List<AiChatAttachmentModel> existing,
  }) {
    final lower = content.toLowerCase();
    final existingRoutes = <String>{};
    final existingTitles = <String>{};
    for (final group in existing) {
      for (final item in group.items) {
        if (item.route != null && item.route!.isNotEmpty) {
          existingRoutes.add(item.route!.trim().toLowerCase());
        }
        final t = (item.title.isNotEmpty ? item.title : item.buttonLabel).trim().toLowerCase();
        if (t.isNotEmpty) existingTitles.add(t);
      }
    }

    final inferred = <AiChatAttachmentItemModel>[];

    void addBtn(String id, String title, String route) {
      final rKey = route.trim().toLowerCase();
      final tKey = title.trim().toLowerCase();
      if (existingRoutes.contains(rKey) || existingTitles.contains(tKey)) return;
      existingRoutes.add(rKey);
      existingTitles.add(tKey);
      inferred.add(
        AiChatAttachmentItemModel(
          id: id,
          title: title,
          route: route,
          buttonLabel: title,
        ),
      );
    }

    if (lower.contains('p2p') ||
        lower.contains('peer-to-peer') ||
        lower.contains('1-on-1') ||
        lower.contains('peer meeting') ||
        lower.contains('schedule a meeting') ||
        lower.contains('scheduling meetings')) {
      addBtn('nav_p2p', 'P2P Meetings', '/p2p-meetings');
      addBtn('nav_add_p2p', 'Schedule P2P Meeting', '/add-p2p-meeting');
    }

    if (lower.contains('speed networking') ||
        lower.contains('speed collaboration') ||
        lower.contains('live peer session')) {
      addBtn('nav_speed', 'Live Peer Sessions', '/speed-networking');
    }

    if (lower.contains('upcoming event') ||
        lower.contains('events near') ||
        lower.contains('register for event')) {
      addBtn('nav_events', 'Upcoming Events', '/events');
    }

    if (lower.contains('unity circle') ||
        lower.contains('join a circle') ||
        lower.contains('circles')) {
      addBtn('nav_circles', 'Unity Circles', '/circles');
    }

    if (lower.contains('referral')) {
      addBtn('nav_referrals', 'My Referrals', '/referrals');
      if (lower.contains('give a referral') ||
          lower.contains('send a referral') ||
          lower.contains('submit a referral')) {
        addBtn('nav_add_referral', 'Give a Referral', '/add-referral');
      }
    }

    if (lower.contains('coin')) {
      addBtn('nav_coins', 'My Coins', '/coins');
      if (lower.contains('claim')) {
        addBtn('nav_claim_coins', 'Claim Coins', '/claim-your-coin');
      }
    }

    if (lower.contains('life impact') || lower.contains('lives impacted')) {
      addBtn('nav_impact', 'Life Impact Score', '/life-impact');
    }

    if (lower.contains('business deal')) {
      addBtn('nav_deals', 'Business Deals', '/business-deals');
    }

    if (lower.contains('testimonial')) {
      addBtn('nav_testimonials', 'Testimonials', '/testimonials');
    }

    if (lower.contains('post an ask') ||
        lower.contains('collaboration ask') ||
        lower.contains('open asks')) {
      addBtn('nav_asks', 'Explore Asks', '/post-ask');
    }

    if (lower.contains('search for peers') ||
        lower.contains('find peers') ||
        lower.contains('peers directory')) {
      addBtn('nav_peers', 'Explore Peers', '/peers');
    }

    if (inferred.isEmpty &&
        (lower.contains('submit a ticket') ||
            lower.contains('support ticket') ||
            lower.contains('raise a ticket'))) {
      addBtn('nav_support', 'Support & Help', '/submit-ticket');
    }

    if (inferred.isEmpty) return existing;

    final updated = List<AiChatAttachmentModel>.from(existing);
    final actionIdx = updated.indexWhere((a) => a.type == 'action_buttons');
    if (actionIdx >= 0) {
      final current = updated[actionIdx];
      updated[actionIdx] = AiChatAttachmentModel(
        type: 'action_buttons',
        title: current.title,
        items: [...current.items, ...inferred].take(5).toList(),
      );
    } else {
      updated.add(
        AiChatAttachmentModel(
          type: 'action_buttons',
          items: inferred.take(4).toList(),
        ),
      );
    }

    return updated;
  }
}

