import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class BuildCirclePeersProgress extends StatelessWidget {
  final int completeCount;
  final int incompleteCount;
  final int minRequired;

  const BuildCirclePeersProgress({
    super.key,
    required this.completeCount,
    required this.incompleteCount,
    required this.minRequired,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (completeCount / minRequired).clamp(0.0, 1.0);
    final isMet = completeCount >= minRequired;
    final remaining = (minRequired - completeCount) > 0 ? (minRequired - completeCount) : 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isMet ? AppColor.success.withValues(alpha: 0.5) : AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('5. Build Your 40', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 14.5)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isMet ? AppColor.success.withValues(alpha: 0.12) : AppColor.badgePinkBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isMet ? AppColor.success.withValues(alpha: 0.3) : AppColor.primaryPink.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '$completeCount / $minRequired Complete',
                  style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700, color: isMet ? AppColor.success : AppColor.primaryPink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$completeCount complete · $incompleteCount incomplete (All 4 fields required: Name, Mobile, Business, Category)',
            style: AppTypography.bodySmall.copyWith(fontSize: 11, color: AppColor.lightTextSecondary),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Container(color: AppColor.lightSurfaceSubtle),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(decoration: const BoxDecoration(gradient: AppColor.brandGradient)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(isMet ? Icons.check_circle_rounded : Icons.info_outline_rounded, size: 14, color: isMet ? AppColor.success : AppColor.lightTextSecondary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  isMet
                      ? 'Goal achieved! All $minRequired peer seats populated.'
                      : 'You have $completeCount complete peers. Need $remaining more complete rows.',
                  style: AppTypography.bodySmall.copyWith(color: isMet ? AppColor.success : AppColor.lightTextSecondary, fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
