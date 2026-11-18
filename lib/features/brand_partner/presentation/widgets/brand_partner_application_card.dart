import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/brand_partner_application_entity.dart';

class BrandPartnerApplicationCard extends StatelessWidget {
  final BrandPartnerApplicationEntity application;
  final VoidCallback onTap;
  final VoidCallback onActivate;

  const BrandPartnerApplicationCard({
    super.key,
    required this.application,
    required this.onTap,
    required this.onActivate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final isLive = application.isLive;
    final isPaidPendingPublish = application.isPaidPendingPublish;
    final isApprovedOnly = application.isApprovedOnly;
    final badgeColor = isLive
        ? AppColor.success
        : (isPaidPendingPublish ? const Color(0xFF10B981) : AppColor.primaryBlue);
    final badgeLabel = isLive
        ? 'ACTIVE'
        : (isPaidPendingPublish
            ? 'PAID • SCHEDULED'
            : (isApprovedOnly ? 'PAYMENT PENDING' : 'PROCESSING'));
    final title = (application.companyName?.isNotEmpty ?? false)
        ? application.companyName!
        : ((application.brandName?.isNotEmpty ?? false)
              ? application.brandName!
              : 'Brand Partner');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isApprovedOnly ? onActivate : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isLive
                  ? AppColor.success.withValues(alpha: 0.5)
                  : (isApprovedOnly
                      ? AppColor.success.withValues(alpha: 0.35)
                      : border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    application.applicationNumber.isNotEmpty
                        ? application.applicationNumber
                        : 'Application',
                    style: AppTypography.labelSmall.copyWith(
                      color: textSec,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeLabel,
                      style: AppTypography.labelSmall.copyWith(
                        color: badgeColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColor.darkTextPrimary
                      : AppColor.lightTextPrimary,
                ),
              ),
              if (application.packageName != null &&
                  application.packageName!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Plan: ${application.packageName!}',
                  style: AppTypography.bodySmall.copyWith(color: textSec),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isLive)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColor.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Published • Live in App',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColor.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColor.success,
                        ),
                      ],
                    )
                  else if (isPaidPendingPublish)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          application.startDate != null
                              ? 'Paid • Starts ${application.startDate}'
                              : 'Payment Done • Scheduled to Go Live',
                          style: AppTypography.labelSmall.copyWith(
                            color: const Color(0xFF10B981),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Color(0xFF10B981),
                        ),
                      ],
                    )
                  else if (isApprovedOnly)
                    InkWell(
                      onTap: onActivate,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColor.primaryBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Pay & Activate',
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Status',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColor.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColor.primaryBlue,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
