import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/primary_pill_button.dart';

class WelcomeActionSection extends StatelessWidget {
  const WelcomeActionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Primary Button: Log In
        PrimaryPillButton(
          label: 'Log In',
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
          showArrow: true,
        ),
        const SizedBox(height: 16),

        // 2. Supporting text: "New to Peers Global?"
        Text(
          'New to Peers Global?',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),

        // 3. Secondary outlined button: Create a free account
        PressableScale(
          onPressed: () => Navigator.of(context).pushNamed(
            AppRoutes.introOnboarding,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.introOnboarding,
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: AppColor.primaryBlue,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                backgroundColor: isDark
                    ? AppColor.darkSurface.withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.9),
              ),
              child: Text(
                'Create a free account',
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColor.primaryBlue,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
