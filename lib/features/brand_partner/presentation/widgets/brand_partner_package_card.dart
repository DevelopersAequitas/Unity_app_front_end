import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/advertiser_package_entity.dart';

class BrandPartnerPackageCard extends StatelessWidget {
  final List<AdvertiserPackageEntity> packages;
  final AdvertiserPackageEntity? selectedPackage;
  final ValueChanged<AdvertiserPackageEntity> onSelect;

  const BrandPartnerPackageCard({
    super.key,
    required this.packages,
    required this.selectedPackage,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Sponsorship Tier',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Standard duration starts at 1 month. You can also extend for higher visibility.',
          style: AppTypography.bodySmall.copyWith(color: textSec),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: packages.map((pkg) {
            final isSelected = selectedPackage?.id == pkg.id ||
                (selectedPackage == null && pkg.durationMonths == 1);
            return InkWell(
              onTap: () => onSelect(pkg),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColor.primaryBlue.withValues(alpha: 0.08)
                      : (isDark ? AppColor.darkSurface : AppColor.lightSurface),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColor.primaryBlue : border,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle_outline : Icons.radio_button_unchecked,
                      size: 20,
                      color: isSelected ? AppColor.primaryBlue : textSec,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pkg.name,
                          style: AppTypography.labelSmall.copyWith(
                            color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '₹${pkg.price.toStringAsFixed(0)} / ${pkg.durationMonths} ${pkg.durationMonths == 1 ? "Month" : "Months"}',
                          style: AppTypography.bodySmall.copyWith(
                            color: isSelected ? AppColor.primaryBlue : textSec,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
