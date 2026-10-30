import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_product_entity.dart';
import 'store_wishlist_button.dart';

class StoreProductCard extends StatelessWidget {
  final StoreProductEntity product;
  final VoidCallback onTap;

  const StoreProductCard({super.key, required this.product, required this.onTap});

  static String _formatNumber(num value) {
    final parts = value.toString().split('.');
    parts[0] = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return parts.join('.');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Container(
                      color: isDark ? Colors.black.withValues(alpha: 0.3) : const Color(0xFFF8FAFC),
                      child: product.primaryImageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.primaryImageUrl,
                              fit: BoxFit.cover,
                              httpHeaders: MediaUrlUtils.authHeaders,
                              errorWidget: (_, url, err) => Center(child: Icon(Icons.shopping_bag_outlined, size: 28, color: textSecondary)),
                            )
                          : Center(child: Icon(Icons.shopping_bag_outlined, size: 28, color: textSecondary)),
                    ),
                  ),
                  if (product.isFeatured)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: isDark ? 0.15 : 0.85),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 0.8),
                        ),
                        child: Text('FEATURED', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w500, color: textPrimary, letterSpacing: 0.4)),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: StoreWishlistButton(product: product, size: 16),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.16 : 0.10),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset('assets/images/coin.png', width: 12, height: 12),
                            const SizedBox(width: 4),
                            Text(_formatNumber(product.coinPrice), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFD97706))),
                          ],
                        ),
                      ),
                      if (product.mrp > 0) ...[
                        const SizedBox(width: 6),
                        Text('₹${_formatNumber(product.mrp)}', style: TextStyle(decoration: TextDecoration.lineThrough, color: textSecondary, fontSize: 10)),
                      ],
                      const Spacer(),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10, color: textSecondary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
