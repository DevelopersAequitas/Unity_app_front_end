import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class AdvertiserKpiGrid extends StatelessWidget {
  final int impressions;
  final int clicks;
  final int uniqueReach;
  final double ctrPercentage;
  final int callbackRequests;

  const AdvertiserKpiGrid({
    super.key,
    required this.impressions,
    required this.clicks,
    required this.uniqueReach,
    required this.ctrPercentage,
    this.callbackRequests = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final items = [
      (
        Icons.remove_red_eye_outlined,
        AppColor.primaryBlue,
        'Total Views',
        impressions.toString(),
      ),
      (
        Icons.ads_click_rounded,
        const Color(0xFF10B981),
        'Total Clicks',
        clicks.toString(),
      ),
      (
        Icons.people_outline_rounded,
        const Color(0xFF8B5CF6),
        'Unique Reach',
        uniqueReach.toString(),
      ),
      (
        Icons.trending_up_rounded,
        const Color(0xFFF59E0B),
        'CTR %',
        '${ctrPercentage.toStringAsFixed(2)}%',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: items
              .map(
                (item) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.$3,
                            style: AppTypography.labelSmall.copyWith(
                              color: textSec,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: item.$2.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(item.$1, size: 16, color: item.$2),
                          ),
                        ],
                      ),
                      Text(
                        item.$4,
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : AppColor.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        // Callback Inquiries Highlight Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? AppColor.primaryBlue.withValues(alpha: 0.3)
                  : const Color(0xFFDBEAFE),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.phone_callback_rounded,
                  size: 20,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Callback Leads / Inquiries',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColor.darkTextPrimary
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Direct callback requests received from peers',
                      style: AppTypography.bodySmall.copyWith(
                        color: textSec,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                callbackRequests.toString(),
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
