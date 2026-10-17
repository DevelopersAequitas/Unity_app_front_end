import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/milestone_entity.dart';
import 'badge_detail_modal.dart';

class BadgeDetailCard extends StatelessWidget {
  final BadgeDetailEntity badge;

  const BadgeDetailCard({super.key, required this.badge});

  static String _formatDate(DateTime dt) {
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${m[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isEarned = badge.status.toLowerCase() == 'earned';
    final dateStr = badge.earnedAt != null ? _formatDate(badge.earnedAt!) : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final text1 = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final text2 = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final imageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 48,
        height: 48,
        child: badge.badgeImageUrl.isNotEmpty
            ? Image.network(
                badge.badgeImageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.workspace_premium_outlined,
                  size: 24,
                  color: AppColor.primaryBlue,
                ),
              )
            : const Icon(
                Icons.workspace_premium_outlined,
                size: 24,
                color: AppColor.primaryBlue,
              ),
      ),
    );

    final statusChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isEarned ? AppColor.success.withValues(alpha: 0.1) : (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isEarned ? 'EARNED' : 'LOCKED',
        style: AppTypography.labelSmall.copyWith(
          color: isEarned ? AppColor.success : text2,
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: InkWell(
        onTap: () => BadgeDetailModal.show(context, badge),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              imageWidget,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            badge.title,
                            style: AppTypography.titleSmall.copyWith(color: text1),
                            maxLines: 1,
                          ),
                        ),
                        statusChip,
                      ],
                    ),
                    if (badge.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        badge.description,
                        style: AppTypography.bodySmall.copyWith(color: text2),
                        maxLines: 2,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress: ${badge.achievedCount} / ${badge.requiredCount}',
                          style: AppTypography.bodySmall.copyWith(color: text2),
                        ),
                        if (dateStr != null)
                          Text(dateStr, style: AppTypography.bodySmall.copyWith(color: text2)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
