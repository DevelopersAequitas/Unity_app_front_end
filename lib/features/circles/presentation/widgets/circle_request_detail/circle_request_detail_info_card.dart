import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class CircleRequestDetailInfoCard extends StatelessWidget {
  final UserCircleRequestEntity request;

  const CircleRequestDetailInfoCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final count = request.recommendedPeers.length;
    final minReq = request.minimumRequired;
    final progress = (count / (minReq > 0 ? minReq : 40)).clamp(0.0, 1.0);
    final isComplete = count >= minReq;

    return Container(
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.lightBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Circle Proposal Overview',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              const Spacer(),
              if (request.circleType != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColor.primaryBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    request.circleType == 'interest'
                        ? 'Interest Circle'
                        : 'Industry Circle',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColor.primaryBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Target Progress Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColor.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isComplete
                    ? AppColor.success.withValues(alpha: 0.3)
                    : AppColor.lightBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recommended Peers Target',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: AppColor.lightTextPrimary,
                      ),
                    ),
                    Text(
                      '$count / $minReq Peers',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: isComplete
                            ? AppColor.success
                            : AppColor.primaryBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppColor.lightBorder,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isComplete ? AppColor.success : AppColor.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Key Specifications Grid
          _buildInfoRow(
            icon: Icons.category_outlined,
            label: 'Category',
            value: request.category?.name ?? 'Category #${request.categoryId}',
          ),
          if (request.founderSubcategoryName != null &&
              request.founderSubcategoryName!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.subdirectory_arrow_right_rounded,
              label: 'Subcategory',
              value: request.founderSubcategoryName!,
            ),
          ],
          if (request.founderBusinessName != null &&
              request.founderBusinessName!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.business_outlined,
              label: 'Founder Business',
              value: request.founderBusinessName!,
            ),
          ],
          if (request.city != null && request.city!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.location_on_outlined,
              label: 'City & Locality',
              value: [
                request.city!,
                if (request.locality != null && request.locality!.isNotEmpty)
                  request.locality!,
              ].join(', '),
            ),
          ],
          if (request.meetingMode != null &&
              request.meetingMode!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.hub_outlined,
              label: 'Meeting Mode',
              value: _formatMeetingMode(request.meetingMode!),
            ),
          ],
          if (request.preferredDay != null &&
              request.preferredDay!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Preferred Meeting',
              value: [
                request.preferredDay!,
                if (request.preferredWeek != null &&
                    request.preferredWeek!.isNotEmpty)
                request.preferredWeek!.toLowerCase().contains('week')
                    ? '(${request.preferredWeek!})'
                    : '(Week ${request.preferredWeek!})',
              ].join(' '),
            ),
          ],
          if (request.preferredTimeSlot != null &&
              request.preferredTimeSlot!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.access_time_rounded,
              label: 'Meeting Time',
              value: request.preferredTimeSlot!,
            ),
          ],
          if (request.targetFirstMeetingDays != null &&
              request.targetFirstMeetingDays! > 0) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.flag_outlined,
              label: 'First Meeting Goal',
              value: 'Within ${request.targetFirstMeetingDays} Days',
            ),
          ],
          if (request.language != null && request.language!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.translate_rounded,
              label: 'Language',
              value: request.language!,
            ),
          ],
          if (request.directorName != null &&
              request.directorName!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Circle Director',
              value: [
                request.directorName!,
                if (request.directorPhone != null &&
                    request.directorPhone!.isNotEmpty)
                  '(${request.directorPhone!})',
              ].join(' '),
            ),
          ],
          if (request.createdAt != null) ...[
            const SizedBox(height: 10),
            _buildInfoRow(
              icon: Icons.event_note_outlined,
              label: 'Submitted On',
              value: _formatDate(request.createdAt!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColor.primaryBlue),
        const SizedBox(width: 8),
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColor.lightTextSecondary,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: AppColor.lightTextPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  String _formatMeetingMode(String mode) {
    switch (mode.toLowerCase()) {
      case 'hybrid':
        return 'Hybrid (Online & In-Person)';
      case 'offline':
      case 'in_person':
        return 'In-Person (Offline)';
      case 'online':
        return 'Online Only';
      default:
        return mode.toUpperCase();
    }
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}
