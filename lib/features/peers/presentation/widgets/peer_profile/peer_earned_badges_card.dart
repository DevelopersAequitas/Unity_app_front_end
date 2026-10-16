import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../milestones/domain/entities/milestone_entity.dart';
import '../../../../profile/domain/entities/profile_entity.dart';
import '../../bloc/peer_profile_bloc.dart';
import '../../bloc/peer_profile_state.dart';

class PeerEarnedBadgesCard extends StatelessWidget {
  final ProfileEntity profile;

  const PeerEarnedBadgesCard({super.key, required this.profile});

  static String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  static String getBadgeValueText(BadgeDetailEntity badge) {
    final count = badge.requiredCount;
    final type = badge.type.toLowerCase().trim();

    if (type.contains('life') || type.contains('impact')) {
      return count > 0 ? '$count+ Lives Impacted' : 'Life Impact Milestone';
    } else if (type.contains('intro') || type.contains('member')) {
      return count == 1 ? '1 Peer Introduction' : '$count Peer Introductions';
    } else if (type.contains('coin')) {
      return count > 0 ? '$count+ Coins Earned' : 'Coins Milestone';
    }

    if (count > 0) {
      return '$count Milestone Value';
    }
    return badge.title;
  }

  static String getBadgeCompactValue(BadgeDetailEntity badge) {
    final count = badge.requiredCount;
    final type = badge.type.toLowerCase().trim();

    if (type.contains('life') || type.contains('impact')) {
      return count > 0 ? '$count+ Lives' : 'Impact';
    } else if (type.contains('intro') || type.contains('member')) {
      return count == 1 ? '1 Intro' : '$count Intros';
    } else if (type.contains('coin')) {
      return count > 0 ? '$count+ Coins' : 'Coins';
    }
    return count > 0 ? '$count' : badge.title;
  }

  static void showBadgeDetailSheet(
    BuildContext context,
    BadgeDetailEntity badge, [
    String? peerName,
  ]) {
    final milestoneValue = getBadgeValueText(badge);
    final earnedDateStr = badge.earnedAt != null
        ? _formatDate(badge.earnedAt!)
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColor.lightSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Bar with Drag Handle & Close Icon
            Row(
              children: [
                const SizedBox(width: 30),
                const Spacer(),
                Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: AppColor.lightBorder,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColor.lightSurfaceMuted,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColor.lightBorder,
                        width: 0.8,
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: AppColor.lightTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Badge Artwork without extra container wrap
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: badge.badgeImageUrl.isNotEmpty
                  ? Image.network(
                      badge.badgeImageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColor.primaryBlue,
                        size: 60,
                      ),
                    )
                  : const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColor.primaryBlue,
                      size: 60,
                    ),
            ),
            const SizedBox(height: 12),
            Text(
              badge.title,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColor.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'EARNED RECOGNITION',
                style: AppTypography.labelSmall.copyWith(
                  color: const Color(0xFF047857),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Prominent Milestone Value Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.military_tech_rounded,
                        size: 16,
                        color: AppColor.primaryBlue,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'MILESTONE VALUE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    milestoneValue,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryBlue,
                      letterSpacing: -0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  // if (badge.achievedCount > 0) ...[
                  //   const SizedBox(height: 5),
                  //   Text(
                  //     'Achieved: ${badge.achievedCount}  •  Milestone Target: ${badge.requiredCount}',
                  //     style: const TextStyle(
                  //       fontSize: 11,
                  //       fontWeight: FontWeight.w500,
                  //       color: AppColor.lightTextSecondary,
                  //     ),
                  //   ),
                  // ],
                ],
              ),
            ),

            if (badge.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '“${badge.description}”',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.lightTextSecondary,
                    fontStyle: FontStyle.italic,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],

            if (earnedDateStr != null) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: AppColor.lightTextTertiary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Awarded on $earnedDateStr',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColor.lightTextSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Container(
      margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                size: 16,
                color: AppColor.primaryBlue,
              ),
              const SizedBox(width: 6),
              const Text(
                'Badges',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColor.lightTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) => Container(
                width: 82,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColor.lightSurfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColor.lightBorder),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PeerProfileBloc, PeerProfileState>(
      builder: (context, state) {
        if (state.isBadgesLoading && state.earnedBadges.isEmpty) {
          if (profile.badgesCount > 0) {
            return _buildSkeleton();
          }
          return const SizedBox.shrink();
        }

        final badges = state.earnedBadges;
        if (badges.isEmpty) {
          return const SizedBox.shrink();
        }

        final totalDisplayCount = badges.length >= profile.badgesCount
            ? badges.length
            : profile.badgesCount;

        return Container(
          margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColor.lightSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColor.primaryBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      size: 16,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Earned Badges',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColor.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$totalDisplayCount',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColor.primaryBlue,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Tap to view milestone',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AppColor.lightTextTertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Badges Horizontal List
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: badges.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final badge = badges[index];
                    return GestureDetector(
                      onTap: () => showBadgeDetailSheet(
                        context,
                        badge,
                        profile.displayName,
                      ),
                      child: Container(
                        width: 82,
                        padding: const EdgeInsets.symmetric(
                          vertical: 7,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.lightSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Badge Artwork without extra container wrap
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: badge.badgeImageUrl.isNotEmpty
                                  ? Image.network(
                                      badge.badgeImageUrl,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.workspace_premium_rounded,
                                                color: AppColor.primaryBlue,
                                                size: 32,
                                              ),
                                    )
                                  : const Icon(
                                      Icons.workspace_premium_rounded,
                                      color: AppColor.primaryBlue,
                                      size: 32,
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              badge.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColor.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                getBadgeCompactValue(badge),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF047857),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
