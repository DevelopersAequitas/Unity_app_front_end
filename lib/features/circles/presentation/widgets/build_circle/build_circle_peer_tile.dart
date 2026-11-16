import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class BuildCirclePeerTile extends StatelessWidget {
  final RecommendedPeerEntity peer;
  final int index;
  final VoidCallback onRemove;

  const BuildCirclePeerTile({
    super.key,
    required this.peer,
    required this.index,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final parts = <String>[];
    if (peer.phone != null && peer.phone!.isNotEmpty) parts.add(peer.phone!);
    if (peer.businessName != null && peer.businessName!.isNotEmpty) {
      parts.add(peer.businessName!);
    }
    if (peer.subcategoryName != null && peer.subcategoryName!.isNotEmpty) {
      parts.add(peer.subcategoryName!);
    } else if (peer.categoryName != null && peer.categoryName!.isNotEmpty) {
      parts.add(peer.categoryName!);
    }
    final subText = parts.join(' • ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColor.lightSurfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: peer.isComplete
              ? AppColor.lightBorder.withValues(alpha: 0.6)
              : AppColor.warning.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColor.brandGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${index + 1}',
              style: AppTypography.labelSmall.copyWith(
                color: AppColor.white,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        peer.name,
                        style: AppTypography.titleSmall.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (peer.isPeer) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.badgeBlueBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Already a Peer',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: AppColor.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (!peer.isComplete) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Incomplete',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: AppColor.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (peer.activeCirclesCount >= 3) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.badgePinkBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'In 3 Circles',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: AppColor.primaryPink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  subText.isNotEmpty
                      ? subText
                      : (peer.phone ?? 'No details entered'),
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10.5,
                    color: AppColor.lightTextSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColor.primaryPink,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Remove',
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
