import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';

class SpeedNetworkingCompletedView extends StatelessWidget {
  final String message;
  final int roundsCompleted;
  final VoidCallback onExit;

  const SpeedNetworkingCompletedView({
    super.key,
    required this.message,
    required this.roundsCompleted,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.success.withValues(alpha: 0.15),
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                size: 44,
                color: AppColor.success,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Session Completed!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: textSecondary,
                height: 1.4,
              ),
            ),
            if (roundsCompleted > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$roundsCompleted peer connections made',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColor.primaryBlue,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            PrimaryPillButton(
              label: 'Exit to Home',
              width: 200,
              height: 48,
              onPressed: onExit,
            ),
          ],
        ),
      ),
    );
  }
}
