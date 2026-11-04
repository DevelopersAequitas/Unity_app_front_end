import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class CircleRequestDetailMetrics extends StatelessWidget {
  final UserCircleRequestSummaryEntity summary;

  const CircleRequestDetailMetrics({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            label: 'Total Peers',
            value: '${summary.totalPeers}',
            color: AppColor.primaryBlue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            label: 'Joined Unity',
            value: '${summary.joinedUnityCount}',
            color: AppColor.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            label: 'In Circle',
            value: '${summary.joinedCircleCount}',
            color: AppColor.primaryPink,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            label: 'Pending',
            value: '${summary.notJoinedUnityCount}',
            color: AppColor.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              fontSize: 9.5,
              color: AppColor.lightTextTertiary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
