import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/models/linkedin_profile_model.dart';
import 'linkedin_identity_card.dart';

class LinkedInProfileHeader extends StatelessWidget {
  final LinkedInProfileModel profile;

  const LinkedInProfileHeader({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        LinkedInIdentityCard(profile: profile),
        const SizedBox(height: 16),
        Text(
          'Tell us more about your business',
          style: AppTypography.titleLarge.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 20,
            color: isDark
                ? AppColor.darkTextPrimary
                : AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Share your business details so peers can discover your offerings and send direct business referrals.',
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w400,
            color: isDark
                ? AppColor.darkTextSecondary
                : AppColor.lightTextSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
