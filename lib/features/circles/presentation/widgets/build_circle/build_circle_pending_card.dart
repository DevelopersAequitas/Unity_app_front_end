import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class BuildCirclePendingCard extends StatelessWidget {
  final UserCircleRequestEntity request;

  const BuildCirclePendingCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColor.brandGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryPink.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColor.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                child: const Icon(Icons.hourglass_top_rounded, color: AppColor.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Application Under Review', style: AppTypography.titleMedium.copyWith(color: AppColor.white, fontWeight: FontWeight.w700)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColor.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
                child: Text(request.status.toUpperCase(), style: AppTypography.labelSmall.copyWith(color: AppColor.white, fontWeight: FontWeight.w700, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(request.circleName, style: AppTypography.titleLarge.copyWith(color: AppColor.white, fontWeight: FontWeight.w800, fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            [
              if (request.category != null) request.category!.name,
              if (request.meetingMode != null && request.meetingMode!.isNotEmpty) request.meetingMode!.toUpperCase(),
              if (request.city != null && request.city!.isNotEmpty) request.city!,
            ].join(' • '),
            style: AppTypography.bodySmall.copyWith(color: AppColor.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColor.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Peers Recommended', style: AppTypography.labelSmall.copyWith(color: AppColor.white)),
                Text('${request.recommendedPeers.length} Peers', style: AppTypography.titleSmall.copyWith(color: AppColor.white, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
