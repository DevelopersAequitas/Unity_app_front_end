import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/advertiser_package_entity.dart';

class AdvertiserPackageItem extends StatelessWidget {
  final AdvertiserPackageEntity package;
  final VoidCallback onTap;

  const AdvertiserPackageItem({
    super.key,
    required this.package,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final badge = package.durationMonths >= 12 ? 'BEST VALUE' : (package.durationMonths >= 6 ? 'POPULAR' : null);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(package.name, style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(color: AppColor.primaryBlue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
                            child: Text(badge, style: AppTypography.labelSmall.copyWith(fontSize: 9, color: AppColor.primaryBlue, fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ],
                    ),
                    if (package.description?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 2),
                      Text(package.description!, style: AppTypography.bodySmall.copyWith(color: textSec, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text('₹${package.price.toStringAsFixed(0)}', style: AppTypography.labelMedium.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
