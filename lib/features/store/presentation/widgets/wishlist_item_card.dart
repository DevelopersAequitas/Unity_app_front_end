import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/wishlist/store_wishlist_bloc.dart';
import '../bloc/wishlist/store_wishlist_event.dart';

class WishlistItemCard extends StatelessWidget {
  final StoreProductEntity product;
  final VoidCallback onTap;

  const WishlistItemCard({super.key, required this.product, required this.onTap});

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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 80,
                height: 80,
                color: isDark ? Colors.black26 : const Color(0xFFF8FAFC),
                child: product.primaryImageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.primaryImageUrl,
                        fit: BoxFit.cover,
                        httpHeaders: MediaUrlUtils.authHeaders,
                        errorWidget: (_, url, err) => Icon(Icons.shopping_bag_outlined, color: textSecondary),
                      )
                    : Icon(Icons.shopping_bag_outlined, color: textSecondary),
              ),
            ),
            const SizedBox(width: 12), 
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.categoryName.isNotEmpty)
                    Text(product.categoryName.toUpperCase(), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w500, color: AppColor.primaryPink, letterSpacing: 0.5)),
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Image.asset('assets/images/coin.png', width: 14, height: 14),
                      const SizedBox(width: 4),
                      Text('${product.coinPrice}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFD97706))),
                      if (product.mrp > 0) ...[
                        const SizedBox(width: 8),
                        Text('₹${product.mrp}', style: TextStyle(decoration: TextDecoration.lineThrough, color: textSecondary, fontSize: 11)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_rounded, color: AppColor.primaryPink, size: 22),
                  onPressed: () {
                    context.read<StoreWishlistBloc>().add(StoreWishlistRemoveRequested(product.id));
                    AppSnackBar.showInfo(context, 'Removed from wishlist');
                  },
                ),
                InkWell(
                  onTap: () {
                    final variantId = product.variants.isNotEmpty ? product.variants.first.id : null;
                    context.read<StoreWishlistBloc>().add(StoreWishlistMoveToCartRequested(product.id));
                    context.read<CartBloc>().add(CartItemAddRequested(productId: product.id, variantId: variantId, quantity: 1));
                    AppSnackBar.showSuccess(context, 'Moved to cart');
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Move to Cart', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
