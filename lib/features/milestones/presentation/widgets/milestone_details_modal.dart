import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/milestone_entity.dart';

class MilestoneDetailsModal {
  static void show(BuildContext context, UpcomingBadgeEntity badge) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final text1 = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final text2 = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(color: surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 32, height: 4, margin: const EdgeInsets.only(bottom: 16), decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(4))),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
                child: badge.badgeImageUrl.isNotEmpty
                    ? Image.network(
                        badge.badgeImageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.workspace_premium_outlined, color: AppColor.white, size: 24),
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.workspace_premium_outlined, color: AppColor.white, size: 24),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Text(badge.title, style: AppTypography.titleMedium.copyWith(color: text1), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text('Next Milestone Goal', style: AppTypography.labelSmall.copyWith(color: AppColor.primaryBlue)),
            if (badge.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(badge.description, style: AppTypography.bodySmall.copyWith(color: text2), textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceMuted, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progress', style: AppTypography.bodySmall.copyWith(color: text2)),
                      Text('${badge.achievedCount} / ${badge.requiredCount}', style: AppTypography.bodySmall.copyWith(color: text1, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      height: 8,
                      color: border,
                      child: LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: constraints.maxWidth * badge.progressPercentage,
                            height: 8,
                            decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('${badge.countNeeded} more to unlock', style: AppTypography.labelSmall.copyWith(color: text2)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: OutlinedButton.styleFrom(foregroundColor: text1, side: BorderSide(color: border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
