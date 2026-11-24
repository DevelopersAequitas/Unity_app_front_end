import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class RegisterTermsNotice extends StatelessWidget {
  const RegisterTermsNotice({super.key});

  static const String termsUrl = 'https://peersglobal.com/terms-of-use';
  static const String privacyUrl = 'https://peersglobal.com/privacy-policy';

  Future<void> _launch(String url) async {
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text.rich(
          TextSpan(
            text: 'By creating an account, you agree to our\n',
            style: AppTypography.bodySmall.copyWith(
              color: secondaryColor,
              fontSize: 11,
              height: 1.4,
            ),
            children: [
              TextSpan(
                text: 'Terms of Service',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColor.primaryBlue,
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColor.primaryBlue,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => _launch(termsUrl),
              ),
              const TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColor.primaryBlue,
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColor.primaryBlue,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => _launch(privacyUrl),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
