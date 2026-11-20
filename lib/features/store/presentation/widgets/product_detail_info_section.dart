import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_product_entity.dart';
import 'product_detail_variant_selector.dart';
import 'store_policy_sheet.dart';

class ProductDetailInfoSection extends StatelessWidget {
  final StoreProductEntity product;
  final bool inStock;
  final int availableStock;
  final int effectivePrice;
  final ProductVariantEntity? selectedVariant;
  final ValueChanged<ProductVariantEntity> onVariantSelected;

  const ProductDetailInfoSection({
    super.key,
    required this.product,
    required this.inStock,
    required this.availableStock,
    required this.effectivePrice,
    this.selectedVariant,
    required this.onVariantSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final isRet = product.returnAllowed;
    final cardBg = isDark
        ? AppColor.darkSurfaceSubtle
        : AppColor.lightSurfaceSubtle;
    final cardBorder = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: _tag(
                  product.categoryName.isNotEmpty
                      ? product.categoryName
                      : 'Merchandise',
                  textSec,
                  isDark,
                ),
              ),
              const SizedBox(width: 8),
              _stockTag(inStock, availableStock),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            product.name,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w500,
              color: textPri,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Image.asset('assets/images/coin.png', width: 22, height: 22),
              const SizedBox(width: 6),
              Text(
                '$effectivePrice Coins',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFD97706),
                ),
              ),
              if (product.mrp > 0) ...[
                const SizedBox(width: 8),
                Text(
                  '₹${product.mrp}',
                  style: TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: textSec,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: isRet
                ? () => StorePolicySheet.show(
                    context,
                    policyKey: 'return_policy',
                    title: 'Return Policy',
                  )
                : null,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8.5,
              ),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cardBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    isRet
                        ? Icons.verified_outlined
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: isRet ? AppColor.primaryBlue : textSec,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isRet
                          ? '${product.returnWindowDays}-Day Returns Available (Tap for Policy)'
                          : 'Non-Returnable Merchandise (Customized / Final Sale)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: textPri,
                      ),
                    ),
                  ),
                  if (isRet)
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Colors.grey,
                    ),
                ],
              ),
            ),
          ),
          ProductDetailVariantSelector(
            variants: product.variants,
            selectedVariant: selectedVariant,
            onVariantSelected: onVariantSelected,
          ),
          const SizedBox(height: 18),
          Text(
            'About Product',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textPri,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.shortDescription.isNotEmpty
                ? product.shortDescription
                : product.description,
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w400,
              color: textSec,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
    decoration: BoxDecoration(
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: 0.15)
            : AppColor.lightBorder,
      ),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color),
    ),
  );

  Widget _stockTag(bool inStock, int count) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
    decoration: BoxDecoration(
      color: inStock
          ? AppColor.success.withValues(alpha: 0.14)
          : AppColor.error.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: inStock
            ? AppColor.success.withValues(alpha: 0.4)
            : AppColor.error.withValues(alpha: 0.3),
      ),
    ),
    child: Text(
      inStock ? 'In Stock ($count)' : 'Out of Stock',
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: inStock ? AppColor.success : AppColor.error,
      ),
    ),
  );
}
