import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/milestone_entity.dart';
import 'badge_detail_card.dart';
import 'upcoming_milestone_card.dart';

class BadgeListView extends StatelessWidget {
  final List<BadgeDetailEntity> badges;
  final String emptyMsg;
  final UpcomingBadgeEntity? upcomingBadge;
  final String categoryLabel;

  const BadgeListView({
    super.key,
    required this.badges,
    required this.emptyMsg,
    this.upcomingBadge,
    required this.categoryLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    if (badges.isEmpty && upcomingBadge == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 48),
          Center(
            child: Text(
              emptyMsg,
              style: AppTypography.bodyMedium.copyWith(color: textSecondary),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        if (upcomingBadge != null)
          UpcomingMilestoneCard(
            upcomingBadge: upcomingBadge!,
            categoryLabel: categoryLabel,
          ),
        if (badges.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'Earned Badges (${badges.length})',
              style: AppTypography.titleMedium.copyWith(color: textPrimary),
            ),
          ),
          ...badges.map((badge) => BadgeDetailCard(badge: badge)),
        ] else if (upcomingBadge != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    size: 24,
                    color: textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No badges earned in this tier yet',
                    style: AppTypography.bodyMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reach your next milestone above to earn your first recognition badge.',
                    style: AppTypography.bodySmall.copyWith(color: textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
