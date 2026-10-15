import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_product_entity.dart';
import 'store_product_card.dart';

class StoreFeaturedSection extends StatelessWidget {
  final List<StoreProductEntity> featuredProducts;
  final ValueChanged<StoreProductEntity> onProductTap;
  final VoidCallback onSeeAllTap;

  const StoreFeaturedSection({
    super.key,
    required this.featuredProducts,
    required this.onProductTap,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    if (featuredProducts.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_outlined, size: 18, color: textColor),
                  const SizedBox(width: 8),
                  Text('Featured Collections', style: AppTypography.titleMedium.copyWith(color: textColor)),
                ],
              ),
              GestureDetector(
                onTap: onSeeAllTap,
                child: Row(
                  children: [
                    Text('View all', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500, color: primaryColor)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, size: 11, color: primaryColor),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: featuredProducts.length,
            separatorBuilder: (_, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final p = featuredProducts[index];
              return SizedBox(width: 150, child: StoreProductCard(product: p, onTap: () => onProductTap(p)));
            },
          ),
        ),
      ],
    );
  }
}
