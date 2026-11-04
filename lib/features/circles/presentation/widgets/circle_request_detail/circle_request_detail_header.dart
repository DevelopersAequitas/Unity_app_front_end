import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class CircleRequestDetailHeader extends StatelessWidget {
  final UserCircleRequestEntity request;

  const CircleRequestDetailHeader({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final statusColor = request.isApproved
        ? AppColor.success
        : (request.isCancelled || request.isRejected)
            ? AppColor.error
            : AppColor.warning;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.circleName, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
                    if (request.category != null) ...[
                      const SizedBox(height: 4),
                      Text(request.category!.name, style: AppTypography.bodySmall.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w500)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
                child: Text(request.status.toUpperCase(), style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w600, color: statusColor, fontSize: 10.5)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildStatusChip(statusColor),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              if (request.city != null && request.city!.isNotEmpty) _buildInfoPill(Icons.location_on_outlined, request.city!),
              if (request.meetingMode != null && request.meetingMode!.isNotEmpty) _buildInfoPill(Icons.hub_outlined, request.meetingMode!.toUpperCase()),
              if (request.meetingFrequency != null && request.meetingFrequency!.isNotEmpty) _buildInfoPill(Icons.calendar_month_outlined, request.meetingFrequency!.toUpperCase()),
            ],
          ),
          if (request.description != null && request.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(request.description!, style: AppTypography.bodySmall.copyWith(color: AppColor.lightTextSecondary)),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(Color color) {
    final msg = request.isApproved
        ? 'Proposal approved! Your circle is active on Unity.'
        : request.isRejected
            ? 'Proposal was not approved by Unity administration.'
            : request.isCancelled
                ? 'Proposal was cancelled by you.'
                : 'Awaiting admin review. You can add more peers below.';
    final icon = request.isApproved
        ? Icons.check_circle_outline_rounded
        : (request.isCancelled || request.isRejected)
            ? Icons.highlight_off_rounded
            : Icons.hourglass_top_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(msg, style: AppTypography.labelSmall.copyWith(color: color, fontSize: 10.5, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _buildInfoPill(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColor.lightTextTertiary),
          const SizedBox(width: 4),
          Text(text, style: AppTypography.labelSmall.copyWith(color: AppColor.lightTextSecondary, fontSize: 11)),
        ],
      );
}
