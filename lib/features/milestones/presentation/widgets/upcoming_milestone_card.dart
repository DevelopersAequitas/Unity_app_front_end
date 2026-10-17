import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/milestone_entity.dart';
import 'milestone_details_modal.dart';

class UpcomingMilestoneCard extends StatelessWidget {
  final UpcomingBadgeEntity upcomingBadge;
  final String categoryLabel;

  const UpcomingMilestoneCard({
    super.key,
    required this.upcomingBadge,
    this.categoryLabel = 'Milestone',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final text1 = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final text2 = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
      child: InkWell(
        onTap: () => MilestoneDetailsModal.show(context, upcomingBadge),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.workspace_premium_outlined, size: 20, color: AppColor.primaryBlue),
                      const SizedBox(width: 8),
                      Text('NEXT MILESTONE', style: AppTypography.labelSmall.copyWith(color: AppColor.primaryBlue)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(8)),
                    child: Text('${upcomingBadge.countNeeded} to unlock', style: AppTypography.labelSmall.copyWith(color: AppColor.white)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(8)),
                    child: upcomingBadge.badgeImageUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              upcomingBadge.badgeImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.workspace_premium_outlined, color: AppColor.white, size: 20),
                            ),
                          )
                        : const Icon(Icons.workspace_premium_outlined, color: AppColor.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(upcomingBadge.title, style: AppTypography.titleSmall.copyWith(color: text1), maxLines: 1),
                        const SizedBox(height: 4),
                        Text(
                          '${upcomingBadge.achievedCount} of ${upcomingBadge.requiredCount} completed (${(upcomingBadge.progressPercentage * 100).toInt()}%)',
                          style: AppTypography.bodySmall.copyWith(color: text2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  height: 4,
                  color: border,
                  child: LayoutBuilder(
                    builder: (context, constraints) => Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: constraints.maxWidth * upcomingBadge.progressPercentage,
                        height: 4,
                        decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
