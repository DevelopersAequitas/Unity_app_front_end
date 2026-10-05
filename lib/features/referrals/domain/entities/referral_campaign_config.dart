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
    final title = json['rewardTitle']?.toString().trim();
    final subtitle = json['rewardSubtitle']?.toString().trim();
    final img = json['rewardImageUrl']?.toString().trim();

    return ReferralCampaignConfig(
      showFloatingBadge: json['showFloatingBadge'] as bool? ?? true,
      autoOpenBadgeScreen: json['autoOpenBadgeScreen'] as bool? ?? false,
      floatingBadgeDelaySeconds:
          (json['floatingBadgeDelaySeconds'] as num?)?.toInt() ?? 10,
      autoOpenDelaySeconds:
          (json['autoOpenDelaySeconds'] as num?)?.toInt() ?? 30,
      rewardTitle: (title != null && title.isNotEmpty)
          ? title
          : "Refer 10 Friends & Win The Book",
      rewardSubtitle: (subtitle != null && subtitle.isNotEmpty)
          ? subtitle
          : "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
      rewardImageUrl: (img != null && img.isNotEmpty && img != 'null') ? img : null,
      showSendInviteButton: json['showSendInviteButton'] as bool? ?? true,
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
