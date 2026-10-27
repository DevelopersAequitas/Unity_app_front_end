import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';

class BrandPartnerPaymentView extends StatelessWidget {
  final BrandPartnerApplicationEntity application;
  final AdvertiserPackageEntity package;
  final bool isLoading;
  final VoidCallback onPay;

  const BrandPartnerPaymentView({
    super.key,
    required this.application,
    required this.package,
    required this.isLoading,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(package.name, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColor.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Verified',
                        style: AppTypography.labelSmall.copyWith(color: AppColor.success, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Duration: ${package.durationMonths} ${package.durationMonths == 1 ? "Month" : "Months"}', style: AppTypography.bodySmall.copyWith(color: textSec)),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Payable Amount', style: AppTypography.bodySmall.copyWith(color: textSec)),
                    Text('₹${package.price.toStringAsFixed(0)} INR', style: AppTypography.titleMedium.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          PrimaryPillButton(
            label: 'Pay ₹${package.price.toStringAsFixed(0)} via Razorpay',
            isLoading: isLoading,
            onPressed: onPay,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 14, color: AppColor.success),
              const SizedBox(width: 4),
              Text('Secured by 256-bit encrypted Razorpay checkout', style: AppTypography.labelSmall.copyWith(color: textSec)),
            ],
          ),
        ],
      ),
    );
  }
}
