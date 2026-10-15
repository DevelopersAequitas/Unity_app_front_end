class ReferralCampaignConfig {
  final bool showFloatingBadge;
  final bool autoOpenBadgeScreen;
  final int floatingBadgeDelaySeconds;
  final int autoOpenDelaySeconds;
  final String rewardTitle;
  final String rewardSubtitle;
  final String? rewardImageUrl;
  final bool showSendInviteButton;

  const ReferralCampaignConfig({
    this.showFloatingBadge = true,
    this.autoOpenBadgeScreen = false,
    this.floatingBadgeDelaySeconds = 10,
    this.autoOpenDelaySeconds = 30,
    this.rewardTitle = "Refer 10 Friends & Win The Book",
    this.rewardSubtitle =
        "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
    this.rewardImageUrl,
    this.showSendInviteButton = true,
  });

  factory ReferralCampaignConfig.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = json;
    if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
      data = data['data'] as Map<String, dynamic>;
    }

    bool parseBool(dynamic val, bool fallback) {
      if (val == null) return fallback;
      if (val is bool) return val;
      final str = val.toString().toLowerCase().trim();
      if (str == 'true' || str == '1' || str == 'yes') return true;
      if (str == 'false' || str == '0' || str == 'no') return false;
      return fallback;
    }

    int parseInt(dynamic val, int fallback) {
      if (val == null) return fallback;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString().trim()) ?? fallback;
    }

    final showBadgeVal = data['showFloatingBadge'] ??
        data['show_floating_badge'] ??
        data['showBadge'] ??
        data['show_badge'] ??
        data['isActive'] ??
        data['is_active'];

    final autoOpenVal = data['autoOpenBadgeScreen'] ??
        data['auto_open_badge_screen'] ??
        data['autoOpen'] ??
        data['auto_open'];

    final badgeDelayVal = data['floatingBadgeDelaySeconds'] ??
        data['floating_badge_delay_seconds'] ??
        data['floating_badge_delay'] ??
        data['floatingBadgeDelay'] ??
        data['badge_delay_seconds'] ??
        data['badge_delay'] ??
        data['badgeDelay'] ??
        data['delay_seconds'] ??
        data['delaySeconds'] ??
        data['delay'] ??
        data['time'] ??
        data['timer'] ??
        data['seconds'];

    final autoOpenDelayVal = data['autoOpenDelaySeconds'] ??
        data['auto_open_delay_seconds'] ??
        data['auto_open_delay'] ??
        data['autoOpenDelay'];

    final titleVal = data['rewardTitle'] ??
        data['reward_title'] ??
        data['title'];

    final subtitleVal = data['rewardSubtitle'] ??
        data['reward_subtitle'] ??
        data['subtitle'] ??
        data['description'];

    final imageVal = data['rewardImageUrl'] ??
        data['reward_image_url'] ??
        data['reward_image'] ??
        data['imageUrl'] ??
        data['image_url'] ??
        data['image'];

    final showSendInviteVal = data['showSendInviteButton'] ??
        data['show_send_invite_button'] ??
        data['showInviteButton'] ??
        data['show_invite_button'];

    final titleStr = titleVal?.toString().trim();
    final subtitleStr = subtitleVal?.toString().trim();
    final imageStr = imageVal?.toString().trim();

    return ReferralCampaignConfig(
      showFloatingBadge: parseBool(showBadgeVal, true),
      autoOpenBadgeScreen: parseBool(autoOpenVal, false),
      floatingBadgeDelaySeconds: parseInt(badgeDelayVal, 10),
      autoOpenDelaySeconds: parseInt(autoOpenDelayVal, 30),
      rewardTitle: (titleStr != null && titleStr.isNotEmpty)
          ? titleStr
          : "Refer 10 Friends & Win The Book",
      rewardSubtitle: (subtitleStr != null && subtitleStr.isNotEmpty)
          ? subtitleStr
          : "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
      rewardImageUrl: (imageStr != null &&
              imageStr.isNotEmpty &&
              imageStr != 'null')
          ? imageStr
          : null,
      showSendInviteButton: parseBool(showSendInviteVal, true),
    );
  }

  Map<String, dynamic> toJson() => {
        'showFloatingBadge': showFloatingBadge,
        'autoOpenBadgeScreen': autoOpenBadgeScreen,
        'floatingBadgeDelaySeconds': floatingBadgeDelaySeconds,
        'autoOpenDelaySeconds': autoOpenDelaySeconds,
        'rewardTitle': rewardTitle,
        'rewardSubtitle': rewardSubtitle,
        'rewardImageUrl': rewardImageUrl,
        'showSendInviteButton': showSendInviteButton,
      };
}
