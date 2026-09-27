import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import 'login_phone_input.dart';
import 'otp_channel_selector.dart';

class LoginFormSection extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController? passwordController;
  final String selectedChannel;
  final String dialCode;
  final String flag;
  final bool isLoading;
  final bool showPasswordField;
  final bool isPasswordObscured;
  final ValueChanged<String> onChannelChanged;
  final ValueChanged<({String dialCode, String flag})> onCountryChanged;
  final VoidCallback onSendOtp;
  final VoidCallback onLoginWithPassword;
  final VoidCallback? onTogglePasswordVisibility;
  final VoidCallback onCreateAccount;

  const LoginFormSection({
    super.key,
    required this.emailController,
    required this.phoneController,
    this.passwordController,
    required this.selectedChannel,
    required this.dialCode,
    required this.flag,
    required this.isLoading,
    this.showPasswordField = false,
    this.isPasswordObscured = true,
    required this.onChannelChanged,
    required this.onCountryChanged,
    required this.onSendOtp,
    required this.onLoginWithPassword,
    this.onTogglePasswordVisibility,
    required this.onCreateAccount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final isWhatsapp = selectedChannel == 'whatsapp';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWhatsapp)
          LoginPhoneInput(
            controller: phoneController,
            dialCode: dialCode,
            flag: flag,
            onCountryChanged: onCountryChanged,
            onSubmitted: onSendOtp,
          )
        else ...[
          AppTextField(
            controller: emailController,
            hintText: 'Email address',
            keyboardType: TextInputType.emailAddress,
            textInputAction:
                showPasswordField ? TextInputAction.next : TextInputAction.done,
            onSubmitted: (_) {
              if (showPasswordField) {
                // Focus password or submit
              } else {
                onSendOtp();
              }
            },
            prefixIcon: Icon(
              Icons.mail_outline_rounded,
              size: 20,
              color: secondaryTextColor,
            ),
          ),
          if (showPasswordField && passwordController != null) ...[
            const SizedBox(height: 14),
            AppTextField(
              controller: passwordController!,
              hintText: 'Password',
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onLoginWithPassword(),
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: secondaryTextColor,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  isPasswordObscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: secondaryTextColor,
                ),
                onPressed: onTogglePasswordVisibility,
              ),
            ),
          ],
        ],
        const SizedBox(height: 16),
        if (!showPasswordField)
          OtpChannelSelector(
            selectedChannel: selectedChannel,
            onChannelChanged: onChannelChanged,
          ),
        const SizedBox(height: 24),
        PrimaryPillButton(
          label: showPasswordField ? 'Sign In' : 'Send OTP',
          isLoading: isLoading,
          onPressed: showPasswordField ? onLoginWithPassword : onSendOtp,
          showArrow: true,
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'New to Peers Global? ',
              style: AppTypography.bodyMedium.copyWith(
                color: secondaryTextColor,
              ),
            ),
            GestureDetector(
              onTap: onCreateAccount,
              behavior: HitTestBehavior.opaque,
              child: Text(
                'Create an account',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColor.primaryBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
