import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/last_month_activity_entity.dart';

class ActivityHeaderCard extends StatelessWidget {
  final LastMonthActivityEntity activity;

  const ActivityHeaderCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalActions = activity.p2pMeetings +
        activity.dealsGiven +
        activity.dealsReceived +
        activity.referralsGiven +
        activity.testimonials;

    final profile = context.watch<ProfileBloc>().state.profile;

    final name = activity.userName.trim().isNotEmpty && activity.userName != 'Peer'
        ? activity.userName.trim()
        : (profile?.displayName.trim().isNotEmpty == true
            ? profile!.displayName.trim()
            : 'Peer');

    final designation = (activity.designation ?? '').trim().isNotEmpty
        ? (activity.designation ?? '').trim()
        : (profile?.designation?.trim() ?? '');

    final company = activity.businessName.trim().isNotEmpty
        ? activity.businessName.trim()
        : (profile?.companyName?.trim() ?? '');

    final city = (activity.city ?? '').trim().isNotEmpty
        ? (activity.city ?? '').trim()
        : (profile?.city?.name.trim() ??
            profile?.businessCity?.trim() ??
            profile?.activeCircle?.city?.name.trim() ??
            '');

    String category = (activity.category ?? '').trim();
    if (category.isEmpty && profile != null) {
      if (profile.categories.isNotEmpty &&
          profile.categories.first.name.trim().isNotEmpty) {
        category = profile.categories.first.name.trim();
      } else if (profile.businessCategory?.trim().isNotEmpty == true) {
        category = profile.businessCategory!.trim();
      } else if (profile.mainBusinessCategory?.trim().isNotEmpty == true) {
        category = profile.mainBusinessCategory!.trim();
      } else if (profile.otherCategoryName?.trim().isNotEmpty == true) {
        category = profile.otherCategoryName!.trim();
      } else if (profile.businessType?.trim().isNotEmpty == true) {
        category = profile.businessType!.trim();
      }
    }

    final photoUrl = activity.profilePhotoUrl.trim().isNotEmpty
        ? activity.profilePhotoUrl.trim()
        : (profile?.profilePhotoUrl?.trim() ?? '');

    final subInfo = [
      if (designation.isNotEmpty) designation,
      if (company.isNotEmpty) company,
    ].join(' • ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.8,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppAvatar(
            imageUrl: photoUrl,
            name: name,
            size: 42,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColor.darkTextPrimary
                        : AppColor.lightTextPrimary,
                    fontSize: 13.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subInfo.isNotEmpty) ...[
                  const SizedBox(height: 1.5),
                  Text(
                    subInfo,
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColor.darkTextSecondary
                          : AppColor.lightTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (city.isNotEmpty || category.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (city.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 11,
                              color: isDark
                                  ? AppColor.darkTextSecondary
                                  : AppColor.lightTextSecondary,
                            ),
                            const SizedBox(width: 1.5),
                            Text(
                              city,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                                color: isDark
                                    ? AppColor.darkTextSecondary
                                    : AppColor.lightTextSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      if (category.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                              color: AppColor.primaryBlue,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppColor.primaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$totalActions Actions',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColor.primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (activity.totalDays > 0)
                  Text(
                    'Last ${activity.totalDays} Days',
                    style: AppTypography.labelSmall.copyWith(
                      color: isDark
                          ? AppColor.darkTextSecondary
                          : AppColor.lightTextSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
