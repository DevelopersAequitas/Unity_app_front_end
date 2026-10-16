import '../../../../core/utils/app_date_formatter.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/milestone_entity.dart';

class MilestoneItemModel {
  final String? transactionId;
  final int amount;
  final int balanceAfter;
  final String reference;
  final String? medalRank;
  final String? title;
  final String? meaning;
  final int threshold;
  final int coinsEarned;
  final DateTime? createdAt;
  final DateTime? achievedAt;

  const MilestoneItemModel({
    this.transactionId,
    this.amount = 0,
    this.balanceAfter = 0,
    this.reference = '',
    this.medalRank,
    this.title,
    this.meaning,
    this.threshold = 0,
    this.coinsEarned = 0,
    this.createdAt,
    this.achievedAt,
  });

  factory MilestoneItemModel.fromJson(Map<String, dynamic> json) {
    return MilestoneItemModel(
      transactionId: json['transaction_id']?.toString() ?? json['id']?.toString(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
      reference: json['reference']?.toString() ?? '',
      medalRank: json['medal_rank']?.toString(),
      title: json['title']?.toString(),
      meaning: json['meaning']?.toString(),
      threshold: (json['threshold'] as num?)?.toInt() ??
          (json['coins_earned'] as num?)?.toInt() ??
          0,
      coinsEarned: (json['coins_earned'] as num?)?.toInt() ??
          (json['threshold'] as num?)?.toInt() ??
          0,
      createdAt: AppDateFormatter.parseUtc(json['created_at']),
      achievedAt: AppDateFormatter.parseUtc(json['achieved_at']) ??
          AppDateFormatter.parseUtc(json['created_at']),
    );
  }

  MilestoneItemEntity toEntity() {
    return MilestoneItemEntity(
      transactionId: transactionId,
      amount: amount,
      balanceAfter: balanceAfter,
      reference: reference,
      medalRank: medalRank,
      title: title,
      meaning: meaning,
      threshold: threshold,
      coinsEarned: coinsEarned,
      createdAt: createdAt,
      achievedAt: achievedAt,
    );
  }
}

class NextMilestoneModel {
  final String medalRank;
  final String title;
  final int threshold;
  final int coinsNeeded;
  final double progressPercentage;

  const NextMilestoneModel({
    required this.medalRank,
    required this.title,
    required this.threshold,
    required this.coinsNeeded,
    required this.progressPercentage,
  });

  factory NextMilestoneModel.fromJson(Map<String, dynamic> json) {
    return NextMilestoneModel(
      medalRank: json['medal_rank']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      threshold: (json['threshold'] as num?)?.toInt() ?? 0,
      coinsNeeded: (json['coins_needed'] as num?)?.toInt() ?? 0,
      progressPercentage:
          (json['progress_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  NextMilestoneEntity toEntity() {
    return NextMilestoneEntity(
      medalRank: medalRank,
      title: title,
      threshold: threshold,
      coinsNeeded: coinsNeeded,
      progressPercentage: progressPercentage,
    );
  }
}

class BadgeDetailModel {
  final String badgeId;
  final String title;
  final String type;
  final String description;
  final String badgeImageUrl;
  final int requiredCount;
  final int achievedCount;
  final String status;
  final DateTime? earnedAt;
  final DateTime? revokedAt;

  const BadgeDetailModel({
    required this.badgeId,
    required this.title,
    required this.type,
    required this.description,
    required this.badgeImageUrl,
    required this.requiredCount,
    required this.achievedCount,
    required this.status,
    this.earnedAt,
    this.revokedAt,
  });

  factory BadgeDetailModel.fromJson(Map<String, dynamic> json) {
    return BadgeDetailModel(
      badgeId: json['badge_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ??
          json['name']?.toString() ??
          json['badge_name']?.toString() ??
          '',
      type: json['type']?.toString() ?? json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      badgeImageUrl: MediaUrlUtils.resolve(
        json['badge_image_url']?.toString() ??
            json['badge_image']?.toString() ??
            json['image_url']?.toString() ??
            json['image']?.toString() ??
            json['icon_url']?.toString() ??
            json['icon']?.toString() ??
            '',
      ),
      requiredCount: (json['required_count'] as num?)?.toInt() ?? 0,
      achievedCount: (json['achieved_count'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ??
          (json['earned_at'] != null || json['is_earned'] == true
              ? 'earned'
              : 'locked'),
      earnedAt: AppDateFormatter.parseUtc(
        json['earned_at'] ?? json['earnedAt'] ?? json['created_at'],
      ),
      revokedAt: AppDateFormatter.parseUtc(
        json['revoked_at'] ?? json['revokedAt'],
      ),
    );
  }

  BadgeDetailEntity toEntity() {
    return BadgeDetailEntity(
      badgeId: badgeId,
      title: title,
      type: type,
      description: description,
      badgeImageUrl: badgeImageUrl,
      requiredCount: requiredCount,
      achievedCount: achievedCount,
      status: status,
      earnedAt: earnedAt,
      revokedAt: revokedAt,
    );
  }
}

class UpcomingBadgeModel {
  final String badgeId;
  final String title;
  final String type;
  final String description;
  final String badgeImageUrl;
  final int requiredCount;
  final int achievedCount;
  final int countNeeded;
  final String status;

  const UpcomingBadgeModel({
    this.badgeId = '',
    required this.title,
    this.type = '',
    this.description = '',
    this.badgeImageUrl = '',
    this.requiredCount = 0,
    this.achievedCount = 0,
    this.countNeeded = 0,
    this.status = 'locked',
  });

  factory UpcomingBadgeModel.fromJson(Map<String, dynamic> json) {
    final req = (json['required_count'] as num?)?.toInt() ??
        (json['threshold'] as num?)?.toInt() ??
        0;
    final ach = (json['achieved_count'] as num?)?.toInt() ?? 0;
    final needed = (json['count_needed'] as num?)?.toInt() ??
        (json['remaining_count'] as num?)?.toInt() ??
        (json['coins_needed'] as num?)?.toInt() ??
        (req - ach > 0 ? req - ach : 0);

    return UpcomingBadgeModel(
      badgeId: json['badge_id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['medal_rank']?.toString() ?? '',
      type: json['type']?.toString() ?? json['category']?.toString() ?? '',
      description: json['description']?.toString() ??
          json['meaning']?.toString() ??
          '',
      badgeImageUrl: MediaUrlUtils.resolve(
        json['badge_image_url']?.toString() ??
            json['badge_image']?.toString() ??
            '',
      ),
      requiredCount: req,
      achievedCount: ach,
      countNeeded: needed,
      status: json['status']?.toString() ?? 'locked',
    );
  }

  UpcomingBadgeEntity toEntity() {
    return UpcomingBadgeEntity(
      badgeId: badgeId,
      title: title,
      type: type,
      description: description,
      badgeImageUrl: badgeImageUrl,
      requiredCount: requiredCount,
      achievedCount: achievedCount,
      countNeeded: countNeeded,
      status: status,
    );
  }
}

class LatestMilestoneModel {
  final int currentCoinsBalance;
  final int totalLifeImpacted;
  final int membersIntroducedCount;
  final MilestoneItemModel? currentMilestone;
  final NextMilestoneModel? nextMilestone;
  final UpcomingBadgeModel? upcomingLifeImpactBadge;
  final UpcomingBadgeModel? upcomingMemberIntroBadge;
  final List<BadgeDetailModel> lifeImpactBadges;
  final List<BadgeDetailModel> coinsBadges;
  final List<BadgeDetailModel> memberIntroBadges;
  final int totalBadgesCount;

  const LatestMilestoneModel({
    required this.currentCoinsBalance,
    this.totalLifeImpacted = 0,
    this.membersIntroducedCount = 0,
    this.currentMilestone,
    this.nextMilestone,
    this.upcomingLifeImpactBadge,
    this.upcomingMemberIntroBadge,
    this.lifeImpactBadges = const [],
    this.coinsBadges = const [],
    this.memberIntroBadges = const [],
    this.totalBadgesCount = 0,
  });

  factory LatestMilestoneModel.fromJson(Map<String, dynamic> json) {
    List<BadgeDetailModel> lifeImpact = [];
    List<BadgeDetailModel> coinsList = [];
    List<BadgeDetailModel> introList = [];

    if (json['badges'] is Map<String, dynamic>) {
      final badgesMap = json['badges'] as Map<String, dynamic>;

      if (badgesMap['life_impact'] is List) {
        lifeImpact = (badgesMap['life_impact'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => BadgeDetailModel.fromJson(e))
            .toList();
      }

      if (badgesMap['coins'] is List) {
        coinsList = (badgesMap['coins'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => BadgeDetailModel.fromJson(e))
            .toList();
      }

      if (badgesMap['member_introduction'] is List) {
        introList = (badgesMap['member_introduction'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => BadgeDetailModel.fromJson(e))
            .toList();
      }
    }

    final int totalCount =
        lifeImpact.length + coinsList.length + introList.length;

    final int lifeImpacted = (json['total_life_impacted'] as num?)?.toInt() ??
        (json['life_impacted_count'] as num?)?.toInt() ??
        (json['total_lives_impacted'] as num?)?.toInt() ??
        (lifeImpact.isNotEmpty
            ? lifeImpact
                .map((e) => e.achievedCount)
                .fold(0, (a, b) => a > b ? a : b)
            : 0);

    final int membersIntroduced =
        (json['members_introduced_count'] as num?)?.toInt() ??
        (json['total_members_introduced'] as num?)?.toInt() ??
        (introList.isNotEmpty
            ? introList
                .map((e) => e.achievedCount)
                .fold(0, (a, b) => a > b ? a : b)
            : 0);

    UpcomingBadgeModel? upcomingLife;
    UpcomingBadgeModel? upcomingIntro;

    // 1. Try parsing from upcoming_badges object
    if (json['upcoming_badges'] is Map<String, dynamic>) {
      final upcomingMap = json['upcoming_badges'] as Map<String, dynamic>;
      if (upcomingMap['life_impact'] is Map<String, dynamic>) {
        upcomingLife = UpcomingBadgeModel.fromJson(
            upcomingMap['life_impact'] as Map<String, dynamic>);
      }
      if (upcomingMap['member_introduction'] is Map<String, dynamic>) {
        upcomingIntro = UpcomingBadgeModel.fromJson(
            upcomingMap['member_introduction'] as Map<String, dynamic>);
      }
    }

    // 2. Fallback to upcoming_milestones list if not found yet
    if (json['upcoming_milestones'] is List) {
      for (final item in json['upcoming_milestones']) {
        if (item is Map<String, dynamic>) {
          final cat =
              (item['category'] ?? item['type'])?.toString().toLowerCase();
          if (upcomingLife == null &&
              (cat == 'life_impact' || cat == 'life_impacted')) {
            upcomingLife = UpcomingBadgeModel.fromJson(item);
          } else if (upcomingIntro == null &&
              (cat == 'member_introduction' ||
                  cat == 'peer_introduction' ||
                  cat == 'members_introduced')) {
            upcomingIntro = UpcomingBadgeModel.fromJson(item);
          }
        }
      }
    }

    return LatestMilestoneModel(
      currentCoinsBalance:
          (json['current_coins_balance'] as num?)?.toInt() ??
          (json['coins_balance'] as num?)?.toInt() ??
          0,
      totalLifeImpacted: lifeImpacted,
      membersIntroducedCount: membersIntroduced,
      currentMilestone: json['current_milestone'] != null
          ? MilestoneItemModel.fromJson(
              json['current_milestone'] as Map<String, dynamic>)
          : null,
      nextMilestone: json['next_milestone'] != null
          ? NextMilestoneModel.fromJson(
              json['next_milestone'] as Map<String, dynamic>)
          : null,
      upcomingLifeImpactBadge: upcomingLife,
      upcomingMemberIntroBadge: upcomingIntro,
      lifeImpactBadges: lifeImpact,
      coinsBadges: coinsList,
      memberIntroBadges: introList,
      totalBadgesCount: totalCount,
    );
  }

  LatestMilestoneEntity toEntity() {
    return LatestMilestoneEntity(
      currentCoinsBalance: currentCoinsBalance,
      totalLifeImpacted: totalLifeImpacted,
      membersIntroducedCount: membersIntroducedCount,
      currentMilestone: currentMilestone?.toEntity(),
      nextMilestone: nextMilestone?.toEntity(),
      upcomingLifeImpactBadge: upcomingLifeImpactBadge?.toEntity(),
      upcomingMemberIntroBadge: upcomingMemberIntroBadge?.toEntity(),
      lifeImpactBadges: lifeImpactBadges.map((e) => e.toEntity()).toList(),
      coinsBadges: coinsBadges.map((e) => e.toEntity()).toList(),
      memberIntroBadges: memberIntroBadges.map((e) => e.toEntity()).toList(),
      totalBadgesCount: totalBadgesCount,
    );
  }
}
