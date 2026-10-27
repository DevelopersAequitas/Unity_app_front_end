import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/advertiser_payment_result_entity.dart';

class BrandPartnerSuccessScreen extends StatelessWidget {
  final AdvertiserPaymentResultEntity result;

  const BrandPartnerSuccessScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppCommonBar(
          title: 'Brand Partnership Live',
          showBack: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColor.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline, size: 40, color: AppColor.success),
              ),
              const SizedBox(height: 24),
              Text(
                'Congratulations!',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Your brand partnership payment is verified and your campaign is now published across Peers Global Unity!',
                style: AppTypography.bodyLarge.copyWith(color: textSec),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
                ),
                child: Column(
                  children: [
                    _InfoRow(label: 'Payment Status', value: result.paymentStatus.toUpperCase(), isSuccess: true),
                    const SizedBox(height: 8),
                    _InfoRow(label: 'Subscription', value: result.subscriptionStatus.toUpperCase(), isSuccess: true),
                    if (result.validFrom != null && result.validTo != null) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: 'Active Validity',
                        value: '${result.validFrom!.split('T').first} to ${result.validTo!.split('T').first}',
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(),
              PrimaryPillButton(
                label: 'Done & Return to Home',
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isSuccess;

  const _InfoRow({required this.label, required this.value, this.isSuccess = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: isSuccess ? AppColor.success : (isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
