import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../core/widgets/primary_pill_button.dart';

class RegStepOtp extends StatelessWidget {
  final TextEditingController otpController;
  final String formattedPhone;
  final int cooldownSeconds;
  final bool isVerifying;
  final VoidCallback onVerify;
  final VoidCallback onResend;

  const RegStepOtp({
    super.key,
    required this.otpController,
    required this.formattedPhone,
    required this.cooldownSeconds,
    required this.isVerifying,
    required this.onVerify,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          'Enter confirmation code',
          style: AppTypography.titleLarge.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We sent a verification code via WhatsApp to $formattedPhone',
          style: AppTypography.bodySmall.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 32),
        // OTP Input
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
          ),
          child: TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              letterSpacing: 8,
              fontWeight: FontWeight.w500,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: '••••••',
              hintStyle: TextStyle(letterSpacing: 8),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Resend section
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (cooldownSeconds > 0)
              Text(
                'Resend code in ${cooldownSeconds}s',
                style: AppTypography.bodySmall.copyWith(
                  color: textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              )
            else
              PressableScale(
                onPressed: onResend,
                child: TextButton(
                  onPressed: onResend,
                  child: Text(
                    'Resend code',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColor.primaryBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const Spacer(),
        PrimaryPillButton(
          label: isVerifying ? 'Verifying...' : 'Verify & Continue',
          onPressed: isVerifying ? null : onVerify,
          showArrow: !isVerifying,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
