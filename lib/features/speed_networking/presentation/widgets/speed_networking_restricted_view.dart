import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';

class SpeedNetworkingRestrictedView extends StatelessWidget {
  final String message;
  final bool isCircleRestricted;
  final VoidCallback onBack;

  const SpeedNetworkingRestrictedView({
    super.key,
    required this.message,
    required this.isCircleRestricted,
    required this.onBack,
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
                color: AppColor.warning.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                size: 32,
                color: AppColor.warning,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isCircleRestricted ? 'Circle Exclusive Session' : 'Access Restricted',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColor.darkTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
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
              label: 'Return to Lobby',
              iconData: Icons.arrow_back_rounded,
              height: 48,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
