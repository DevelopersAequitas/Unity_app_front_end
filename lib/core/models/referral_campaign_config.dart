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
    this.autoOpenBadgeScreen = true,
    this.floatingBadgeDelaySeconds = 10,
    this.autoOpenDelaySeconds = 30,
    this.rewardTitle = "Refer 10 Friends & Win The Book",
    this.rewardSubtitle = "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
    this.rewardImageUrl,
    this.showSendInviteButton = true,
  });

  factory ReferralCampaignConfig.fromJson(Map<String, dynamic> json) {
    return ReferralCampaignConfig(
      showFloatingBadge: json['showFloatingBadge'] ?? true,
      autoOpenBadgeScreen: json['autoOpenBadgeScreen'] ?? true,
      floatingBadgeDelaySeconds: json['floatingBadgeDelaySeconds'] ?? 10,
      autoOpenDelaySeconds: json['autoOpenDelaySeconds'] ?? 30,
      rewardTitle: json['rewardTitle'] ?? "Refer 10 Friends & Win The Book",
      rewardSubtitle: json['rewardSubtitle'] ?? "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
      rewardImageUrl: json['rewardImageUrl'],
      showSendInviteButton: json['showSendInviteButton'] ?? true,
    );
  }
}

class DummyReferralCampaignService {
  static Future<ReferralCampaignConfig> fetchConfig() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return const ReferralCampaignConfig(
      showFloatingBadge: true,
      autoOpenBadgeScreen: true,
      floatingBadgeDelaySeconds: 10,
      autoOpenDelaySeconds: 30,
      rewardTitle: "Refer 10 Friends & Win The Book",
      rewardSubtitle: "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
      rewardImageUrl: null, // Will use default asset if null
      showSendInviteButton: true,
    );
  }
}
