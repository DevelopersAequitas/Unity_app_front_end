import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';

class AuthLegalFooter extends StatelessWidget {
  const AuthLegalFooter({super.key});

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
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'By signing up, you agree to our ',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12,
              color: textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          GestureDetector(
            onTap: () => _launch(privacyUrl),
            child: Text(
              'Privacy Policy',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12,
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: AppColor.primaryBlue,
              ),
            ),
          ),
          Text(
            ', and ',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12,
              color: textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          GestureDetector(
            onTap: () => _launch(termsUrl),
            child: Text(
              'Terms of Use',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12,
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: AppColor.primaryBlue,
              ),
            ),
          ),
          Text(
            '.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12,
              color: textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
