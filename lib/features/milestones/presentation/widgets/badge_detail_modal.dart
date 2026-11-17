import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../domain/entities/milestone_entity.dart';

class BadgeDetailModal {
  static void show(BuildContext context, BadgeDetailEntity badge) {
    final isEarned = badge.status.toLowerCase() == 'earned';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final text1 = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final text2 = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final referralLink = InviteShareHelper.getReferralUrl(
      InviteShareHelper.getCurrentReferralCode(),
    );
    final shareMsg =
        'I am happy to share that I have been recognised as a ${badge.title} by Peers Global.\n\n'
        'This milestone represents my contribution towards building the World\'s First Community of Collaboration.\n'
        'Every connection can create an opportunity. Every contribution can create impact.\n\n'
        '"One new Peer. More lives impacted. One step closer to 1 Million."\n\n'
        'Want to be part of the journey?\n'
        'Join Peers Global through my invitation:\n'
        '$referralLink';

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
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.workspace_premium_outlined, color: AppColor.primaryBlue, size: 48),
                      )
                    : const Icon(Icons.workspace_premium_outlined, color: AppColor.primaryBlue, size: 48),
              ),
            ),
            const SizedBox(height: 12),
            Text(badge.title, style: AppTypography.titleMedium.copyWith(color: text1), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(isEarned ? 'EARNED BADGE' : 'LOCKED BADGE', style: AppTypography.labelSmall.copyWith(color: isEarned ? AppColor.success : text2)),
            if (badge.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(badge.description, style: AppTypography.bodySmall.copyWith(color: text2), textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceMuted, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Progress', style: AppTypography.bodySmall.copyWith(color: text2)),
                  Text('${badge.achievedCount} / ${badge.requiredCount}', style: AppTypography.bodySmall.copyWith(color: text1, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (isEarned) ...[
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => SharePlus.instance.share(ShareParams(text: shareMsg)),
                        icon: const Icon(Icons.share_outlined, size: 20),
                        label: const Text('Share Badge'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColor.primaryBlue, side: const BorderSide(color: AppColor.primaryBlue), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(foregroundColor: text2, side: BorderSide(color: border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Close'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
