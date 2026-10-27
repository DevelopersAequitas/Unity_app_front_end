import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class AdvertiserCampaignCard extends StatelessWidget {
  final String brandName;
  final String? packageName;
  final String? validFrom;
  final String? validTo;
  final int daysLeft;

  const AdvertiserCampaignCard({
    super.key,
    required this.brandName,
    this.packageName,
    this.validFrom,
    this.validTo,
    required this.daysLeft,
  });

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColor.success, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text('LIVE & PUBLISHED', style: AppTypography.labelSmall.copyWith(color: AppColor.success, fontWeight: FontWeight.w500)),
                ],
              ),
              if (daysLeft > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColor.primaryBlue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                  child: Text('$daysLeft days left', style: AppTypography.labelSmall.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w500, fontSize: 11)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(brandName, style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w500)),
          if (packageName != null && packageName!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Plan: $packageName', style: AppTypography.bodySmall.copyWith(color: textSec)),
          ],
          if (validFrom != null || validTo != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: textSec.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  const Icon(Icons.date_range_rounded, size: 16, color: AppColor.primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_formatDate(validFrom)}  →  ${_formatDate(validTo)}',
                      style: AppTypography.labelSmall.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
