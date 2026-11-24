import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/referral_entity.dart';
import '../../domain/entities/referral_status_entity.dart';

class ReferralStatusUpdateSheet extends StatelessWidget {
  final ReferralEntity referral;
  final List<ReferralStatusEntity> availableStatuses;
  final Function(int statusId, String statusName) onStatusSelected;

  const ReferralStatusUpdateSheet({
    super.key,
    required this.referral,
    required this.availableStatuses,
    required this.onStatusSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required ReferralEntity referral,
    required List<ReferralStatusEntity> availableStatuses,
    required Function(int statusId, String statusName) onStatusSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.transparent,
      isScrollControlled: true,
      builder: (_) => ReferralStatusUpdateSheet(
        referral: referral,
        availableStatuses: availableStatuses,
        onStatusSelected: onStatusSelected,
      ),
    );
  }

  IconData _getStatusIcon(int? id, String name) {
    if (id != null) {
      switch (id) {
        case 1:
          return Icons.hourglass_top_rounded;
        case 2:
          return Icons.phone_in_talk_rounded;
        case 3:
          return Icons.phone_missed_rounded;
        case 4:
          return Icons.check_circle_rounded;
        case 5:
          return Icons.task_alt_rounded;
        case 6:
          return Icons.cancel_outlined;
        case 7:
          return Icons.do_not_disturb_on_outlined;
        case 8:
          return Icons.lock_outline_rounded;
      }
    }
    final s = name.toLowerCase();
    if (s.contains('not contacted') || s.contains('pending')) return Icons.hourglass_top_rounded;
    if (s.contains('no response')) return Icons.phone_missed_rounded;
    if (s.contains('contacted')) return Icons.phone_in_talk_rounded;
    if (s.contains('got the business') || s.contains('got business')) return Icons.check_circle_rounded;
    if (s.contains('got things done') || s.contains('testimonial')) return Icons.task_alt_rounded;
    if (s.contains('did not get')) return Icons.cancel_outlined;
    if (s.contains('not a good fit')) return Icons.do_not_disturb_on_outlined;
    if (s.contains('confidential')) return Icons.lock_outline_rounded;
    return Icons.circle_outlined;
  }

  Color _getStatusColor(int? id, String name) {
    if (id != null) {
      switch (id) {
        case 1:
          return const Color(0xFF757575); // Not Contacted Yet (grey 600)
        case 2:
          return const Color(0xFFFFA000); // Contacted (amber 700)
        case 3:
          return const Color(0xFF1E88E5); // No Response (blue 600)
        case 4:
          return const Color(0xFF43A047); // Got The Business (green 600)
        case 5:
          return const Color(0xFF00897B); // Got things done (teal 600)
        case 6:
          return const Color(0xFFE53935); // Did Not Get The Business (red 600)
        case 7:
          return const Color(0xFFF57C00); // Not a Good Fit (orange 700)
        case 8:
          return const Color(0xFF37474F); // Confidential (blueGrey 800)
      }
    }
    final s = name.toLowerCase();
    if (s.contains('not contacted') || s.contains('pending')) {
      return const Color(0xFF757575);
    } else if (s.contains('no response')) {
      return const Color(0xFF1E88E5);
    } else if (s.contains('contacted')) {
      return const Color(0xFFFFA000);
    } else if (s.contains('got the business') || s.contains('got business')) {
      return const Color(0xFF43A047);
    } else if (s.contains('got things done') || s.contains('testimonial') || s.contains('done')) {
      return const Color(0xFF00897B);
    } else if (s.contains('did not get') || s.contains('lost') || s.contains('rejected')) {
      return const Color(0xFFE53935);
    } else if (s.contains('not a good fit') || s.contains('not qualified') || s.contains('not fit')) {
      return const Color(0xFFF57C00);
    } else if (s.contains('confidential')) {
      return const Color(0xFF37474F);
    }
    return const Color(0xFF1E88E5);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: 20 + math.max(
          MediaQuery.paddingOf(context).bottom,
          MediaQuery.viewPaddingOf(context).bottom,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColor.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Update Referral Status',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 17,
              color: AppColor.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'For "${referral.referralOf}"',
            style: AppTypography.bodySmall.copyWith(
              color: AppColor.lightTextTertiary,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 16),

          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.65,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: availableStatuses.map((status) {
                  final isSelected = status.id == referral.statusId ||
                      status.name.toLowerCase() == referral.statusName.toLowerCase();
                  final color = _getStatusColor(status.id, status.name);
                  final icon = _getStatusIcon(status.id, status.name);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: isSelected
                          ? color.withValues(alpha: 0.08)
                          : AppColor.lightSurfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          onStatusSelected(status.id, status.name);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? color.withValues(alpha: 0.5)
                                  : AppColor.lightBorder,
                              width: isSelected ? 1.4 : 0.8,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(icon, size: 18, color: color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  status.name,
                                  style: AppTypography.titleMedium.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? color
                                        : AppColor.lightTextPrimary,
                                  ),
                                ),
                              ),
                              // Colored indicator box with checkmark (matching old UI)
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
