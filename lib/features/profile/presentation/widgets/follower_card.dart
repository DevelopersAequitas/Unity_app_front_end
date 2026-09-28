import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/follower_entity.dart';

class FollowerCard extends StatelessWidget {
  final FollowerEntity follower;
  final bool isLoading;
  final VoidCallback onToggleFollow;

  const FollowerCard({
    super.key,
    required this.follower,
    required this.isLoading,
    required this.onToggleFollow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final secondaryText = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final subtitle = [
      if (follower.designation?.isNotEmpty ?? false) follower.designation!,
      if (follower.companyName?.isNotEmpty ?? false) follower.companyName!,
    ].join(' · ');

    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.peerProfile, arguments: follower.id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
        ),
        child: Row(
          children: [
            AppAvatar(
              imageUrl: follower.profilePhotoUrl,
              name: follower.name,
              size: 48,
              showOnlineBadge: true,
              isOnline: follower.isOnline,
              isPro: follower.isPro,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          follower.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w500,
                            color: primaryText,
                          ),
                        ),
                      ),
                      if (follower.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, size: 14, color: AppColor.primaryBlue),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(color: secondaryText),
                    ),
                  ],
                  if (follower.city?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 12, color: AppColor.lightTextTertiary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            follower.city!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(color: AppColor.lightTextTertiary, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 32,
              child: OutlinedButton(
                onPressed: isLoading ? null : onToggleFollow,
                style: OutlinedButton.styleFrom(
                  backgroundColor: follower.isFollowing
                      ? (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle)
                      : AppColor.primaryBlue,
                  foregroundColor: follower.isFollowing ? primaryText : AppColor.white,
                  side: BorderSide(color: follower.isFollowing ? (isDark ? AppColor.darkBorder : AppColor.lightBorder) : AppColor.primaryBlue),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: isLoading
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.primaryBlue))
                    : Text(
                        follower.isFollowing ? 'Following' : 'Follow',
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.w500,
                          color: follower.isFollowing ? primaryText : AppColor.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
