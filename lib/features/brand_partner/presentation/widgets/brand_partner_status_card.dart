import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';
import 'brand_partner_detail_row.dart';

class BrandPartnerStatusCard extends StatelessWidget {
  final BrandPartnerApplicationEntity application;
  final AdvertiserPackageEntity? package;
  final bool isApproved;

  const BrandPartnerStatusCard({
    super.key,
    required this.application,
    required this.package,
    required this.isApproved,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLive = application.isLive;
    final approvedOnly = !isLive && isApproved;

    final statusText = isLive
        ? 'ACTIVE'
        : (approvedOnly ? 'APPROVED' : 'UNDER REVIEW');
    final statusColor = (isLive || approvedOnly)
        ? AppColor.success
        : AppColor.primaryBlue;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
            ),
          ),
          child: Column(
            children: [
              BrandPartnerDetailRow(
                label: 'Application No.',
                value: application.applicationNumber.isNotEmpty
                    ? application.applicationNumber
                    : 'Submitted',
              ),
              const SizedBox(height: 10),
              BrandPartnerDetailRow(
                label: 'Current Status',
                value: statusText,
                isHighlight: true,
              ),
              if (package != null) ...[
                const SizedBox(height: 10),
                BrandPartnerDetailRow(label: 'Package', value: package!.name),
                const SizedBox(height: 10),
                BrandPartnerDetailRow(
                  label: 'Plan Fee',
                  value:
                      '₹${package!.price.toInt()} / ${package!.durationMonths} Month${package!.durationMonths > 1 ? "s" : ""}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: statusColor.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isLive
                    ? Icons.verified_rounded
                    : (approvedOnly ? Icons.check_circle_outline : Icons.sync),
                size: 18,
                color: statusColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isLive
                      ? 'Payment completed! Your brand partner listing is active & published.'
                      : (approvedOnly
                          ? 'Ready for activation. Tap below to launch your partner listing!'
                          : 'Auto-updating status in real-time. Stretch / pull down to refresh.'),
                  style: AppTypography.labelSmall.copyWith(
                    color: isDark
                        ? AppColor.darkTextPrimary
                        : AppColor.lightTextPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
