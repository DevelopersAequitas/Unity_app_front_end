import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';

class SpeedNetworkingPaymentPendingView extends StatelessWidget {
  final String message;
  final VoidCallback onRetryPayment;
  final VoidCallback onCancel;

  const SpeedNetworkingPaymentPendingView({
    super.key,
    required this.message,
    required this.onRetryPayment,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColor.primaryPink.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.payment_outlined,
                size: 32,
                color: AppColor.primaryPink,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Entry Fee Required',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColor.darkTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message.isNotEmpty
                  ? message
                  : 'Please complete the entry fee to join this speed collaboration session.',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColor.darkTextSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            PrimaryPillButton(
              label: 'Pay & Enter Session',
              iconData: Icons.lock_open_rounded,
              height: 48,
              onPressed: onRetryPayment,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onCancel,
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.darkTextSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
