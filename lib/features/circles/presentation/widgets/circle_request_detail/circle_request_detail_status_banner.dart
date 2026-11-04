import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class CircleRequestDetailStatusBanner extends StatelessWidget {
  final UserCircleRequestEntity request;

  const CircleRequestDetailStatusBanner({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    if (request.isPending || request.isUnderReview) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColor.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.warning.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 16, color: AppColor.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Under Admin Review • You can add more recommended peers anytime',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColor.lightTextPrimary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isApproved = request.isApproved;
    final color = isApproved ? AppColor.success : AppColor.error;
    final icon = isApproved ? Icons.verified_rounded : Icons.info_outline_rounded;
    final title = isApproved
        ? 'Circle Approved & Formed!'
        : request.isCancelled
            ? 'Proposal Cancelled'
            : 'Proposal Not Approved';
    final desc = isApproved
        ? 'Admin has approved your proposal! Your circle is now live on Unity.'
        : request.isCancelled
            ? 'This circle proposal was cancelled by you.'
            : 'This proposal was reviewed and declined by the Unity administration team.';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.lightTextSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

