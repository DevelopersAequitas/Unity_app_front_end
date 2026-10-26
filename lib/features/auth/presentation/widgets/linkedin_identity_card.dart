import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/models/linkedin_profile_model.dart';

class LinkedInIdentityCard extends StatelessWidget {
  final LinkedInProfileModel profile;

  const LinkedInIdentityCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF0A66C2), width: 1.5),
            ),
            child: ClipOval(
              child: profile.avatar != null && profile.avatar!.isNotEmpty
                  ? Image.network(
                      profile.avatar!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildDefaultAvatar(profile),
                    )
                  : _buildDefaultAvatar(profile),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        profile.fullName.isNotEmpty
                            ? profile.fullName
                            : 'LinkedIn Member',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : AppColor.lightTextPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // const SizedBox(width: 4),
                    // const Icon(
                    //   Icons.verified_rounded,
                    //   size: 16,
                    //   color: Color(0xFF0A66C2),
                    // ),
                  ],
                ),
                if (profile.email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    profile.email,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w400,
                      color: isDark
                          ? AppColor.darkTextSecondary
                          : AppColor.lightTextSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Connected via LinkedIn',
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0A66C2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(LinkedInProfileModel profile) {
    final initials =
        (profile.firstName.isNotEmpty ? profile.firstName[0] : '') +
        (profile.lastName.isNotEmpty ? profile.lastName[0] : '');
    return Container(
      color: const Color(0xFF0A66C2).withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        initials.isNotEmpty ? initials.toUpperCase() : 'IN',
        style: const TextStyle(
          color: Color(0xFF0A66C2),
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
    );
  }
}
