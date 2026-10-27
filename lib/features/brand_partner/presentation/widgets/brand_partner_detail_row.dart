import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class BrandPartnerDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const BrandPartnerDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: isHighlight
                  ? (value.contains('APPROVED') || value.contains('ACTIVE') || value.contains('PAID')
                      ? AppColor.success
                      : AppColor.primaryBlue)
                  : (isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
