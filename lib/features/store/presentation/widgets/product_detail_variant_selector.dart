import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_product_entity.dart';

class ProductDetailVariantSelector extends StatelessWidget {
  final List<ProductVariantEntity> variants;
  final ProductVariantEntity? selectedVariant;
  final ValueChanged<ProductVariantEntity> onVariantSelected;

  const ProductDetailVariantSelector({
    super.key,
    required this.variants,
    this.selectedVariant,
    required this.onVariantSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (variants.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text('Select Variant', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPri)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: variants.map((v) {
            final isSelected = selectedVariant?.id == v.id;
            return InkWell(
              onTap: () => onVariantSelected(v),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColor.brandGradient : null,
                  color: isSelected
                      ? null
                      : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColor.primaryPink
                        : (isDark ? Colors.white.withValues(alpha: 0.15) : AppColor.lightBorder),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      v.name,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : textPri),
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
