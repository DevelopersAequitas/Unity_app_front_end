import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../utils/social_auth_helper.dart';
import 'auth_options/social_auth_button.dart';

class WelcomeActionSection extends StatefulWidget {
  const WelcomeActionSection({super.key});

  @override
  State<WelcomeActionSection> createState() => _WelcomeActionSectionState();
}

class _WelcomeActionSectionState extends State<WelcomeActionSection> {
  bool _isAppleLoading = false;

  Future<void> _handleAppleSignIn() async {
    setState(() => _isAppleLoading = true);
    final result = await SocialAuthHelper.signInWithApple(context);
    if (!mounted) return;
    setState(() => _isAppleLoading = false);
    await SocialAuthHelper.completeSocialSignIn(
      context,
      result,
      fallbackError: 'Apple authentication failed.',
    );
  }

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
          onPressed: _isAppleLoading
              ? null
              : () => Navigator.of(context).pushNamed(AppRoutes.login),
          showArrow: true,
        ),
        const SizedBox(height: 12),

        // 2. Sign in with Apple
        SocialAuthButton(
          label: 'Continue with Apple',
          backgroundColor: isDark ? Colors.white : Colors.black,
          textColor: isDark ? Colors.black : Colors.white,
          border: BorderSide.none,
          icon: SvgPicture.asset(
            'assets/icons-svg/apple_logo.svg',
            width: 22,
            height: 22,
            colorFilter: ColorFilter.mode(
              isDark ? Colors.black : Colors.white,
              BlendMode.srcIn,
            ),
          ),
          isLoading: _isAppleLoading,
          onPressed: _isAppleLoading ? null : _handleAppleSignIn,
        ),
        const SizedBox(height: 16),

        // 3. Supporting text: "New to Peers Global?"
        Text(
          'New to Peers Global?',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),

        // 4. Secondary outlined button: Create a free account
        PressableScale(
          onPressed: _isAppleLoading
              ? null
              : () => Navigator.of(context).pushNamed(
                    AppRoutes.introOnboarding,
                  ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: _isAppleLoading
                  ? null
                  : () => Navigator.of(context).pushNamed(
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
