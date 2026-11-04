import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class CircleRequestDetailPeerTile extends StatelessWidget {
  final RecommendedPeerEntity peer;

  const CircleRequestDetailPeerTile({super.key, required this.peer});

  @override
  Widget build(BuildContext context) {
    final photo = peer.profilePhotoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    final initial = peer.name.isNotEmpty ? peer.name[0].toUpperCase() : '?';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.lightBorder.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: peer.hasJoinedUnity
                ? AppColor.success.withValues(alpha: 0.15)
                : AppColor.primaryBlue.withValues(alpha: 0.1),
            backgroundImage: hasPhoto ? NetworkImage(photo) : null,
            child: !hasPhoto
                ? Text(
                    initial,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: peer.hasJoinedUnity
                          ? AppColor.success
                          : AppColor.primaryBlue,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.name,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (peer.phone != null && peer.phone!.isNotEmpty)
                      peer.phone!,
                    if (peer.businessName != null &&
                        peer.businessName!.isNotEmpty)
                      peer.businessName!,
                    if (peer.subcategoryName != null &&
                        peer.subcategoryName!.isNotEmpty)
                      peer.subcategoryName!
                    else if (peer.categoryName != null &&
                        peer.categoryName!.isNotEmpty)
                      peer.categoryName!,
                  ].join(' • '),
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10.5,
                    color: AppColor.lightTextTertiary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _buildTrackingBadge(
                      label: peer.hasJoinedUnity
                          ? 'Joined Unity App'
                          : 'Not on Unity',
                      isPositive: peer.hasJoinedUnity,
                    ),
                    if (peer.hasJoinedCircle)
                      _buildTrackingBadge(
                        label:
                            'Enrolled in Circle (${peer.circleRole ?? 'Member'})',
                        isPositive: true,
                        customColor: AppColor.primaryPink,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingBadge({
    required String label,
    required bool isPositive,
    Color? customColor,
  }) {
    final color =
        customColor ??
        (isPositive ? AppColor.success : AppColor.lightTextTertiary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          fontSize: 9.5,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}
