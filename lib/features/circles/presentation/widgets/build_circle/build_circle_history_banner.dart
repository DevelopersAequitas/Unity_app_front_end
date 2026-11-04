import 'package:flutter/material.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class BuildCircleHistoryBanner extends StatelessWidget {
  final UserCircleRequestEntity request;

  const BuildCircleHistoryBanner({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    if (!request.isApproved && !request.isRejected) {
      return const SizedBox.shrink();
    }

    final isApproved = request.isApproved;
    final color = isApproved ? AppColor.success : AppColor.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isApproved ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isApproved ? 'Previous Circle Approved' : 'Previous Proposal Not Approved',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isApproved
                      ? 'Your circle proposal for "${request.circleName}" was approved. You can submit another proposal below.'
                      : 'Your application for "${request.circleName}" was not approved by admin. You may apply again below.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.lightTextSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (isApproved)
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.circleRequestDetail,
                  arguments: request.id,
                );
              },
              child: const Text('View', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

