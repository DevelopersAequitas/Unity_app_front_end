import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/cart/cart_state.dart';
import 'store_coin_celebration.dart';
import 'store_wishlist_button.dart';
import 'wishlist_variant_picker_sheet.dart';

class StoreProductCard extends StatelessWidget {
  final StoreProductEntity product;
  final VoidCallback onTap;
  final bool showAddToCart;

  const StoreProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.showAddToCart = false,
  });

  static String _formatNumber(num value) {
    final parts = value.toString().split('.');
    parts[0] = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return parts.join('.');
  }

  Map<String, String>? _resolveHeaders(String url) {
    if (url.contains('/api/v1/files/') || url.contains('/api/files/')) {
      return MediaUrlUtils.authHeaders;
    }
    return null;
  }

  Widget _buildPlaceholder(
    BuildContext context,
    bool isDark, {
    String? debugReason,
  }) {
    if (debugReason != null) {
      debugPrint(debugReason);
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF1E222D),
                  const Color(0xFF171A23),
                ]
              : [
                  const Color(0xFFF8FAFC),
                  const Color(0xFFEFF4F9),
                ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SvgPicture.asset(
                    'assets/icons-svg/peers_store_2d.svg',
                    fit: BoxFit.contain,
                    placeholderBuilder: (_) => Image.asset(
                      'assets/logo/peers_global_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'PEERS STORE',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : borderColor,
            width: 1.0,
          ),   
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.40)
                  : const Color(0xFF64748B).withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                    child: product.primaryImageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: product.primaryImageUrl,
                            fit: BoxFit.cover,
                            httpHeaders: _resolveHeaders(
                              product.primaryImageUrl,
                            ),
                            placeholder: (_, __) => Container(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : const Color(0xFFF8FAFC),
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                            errorWidget: (_, url, err) => _buildPlaceholder(
                              context,
                              isDark,
                              debugReason:
                                  '❌ [StoreProductCard] Image FAILED for "${product.name}" (URL: $url): $err',
                            ),
                          )
                        : _buildPlaceholder(
                            context,
                            isDark,
                            debugReason:
                                '⚠️ [StoreProductCard] No image in backend JSON for "${product.name}" (ID: ${product.id})',
                          ),
                  ),
                  if (product.isFeatured)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: (isDark ? Colors.black : Colors.white)
                              .withValues(alpha: isDark ? 0.65 : 0.85),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                                : Colors.black.withValues(alpha: 0.1),
                            width: 0.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 10,
                              color: Color(0xFFF59E0B),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'FEATURED',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFFFDE68A)
                                    : textPrimary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (isDark ? const Color(0xFF1E222D) : Colors.white)
                            .withValues(alpha: isDark ? 0.80 : 0.90),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.15)
                              : Colors.black.withValues(alpha: 0.06),
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.3 : 0.06,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: StoreWishlistButton(product: product, size: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 34,
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                        fontSize: 12.5,
                        height: 1.25,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                                    const Color(0xFF2E2412),
                                    const Color(0xFF1F1A10),
                                  ]
                                : [
                                    const Color(0xFFFEF3C7),
                                    const Color(
                                      0xFFFDE68A,
                                    ).withValues(alpha: 0.7),
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(
                              0xFFF59E0B,
                            ).withValues(alpha: isDark ? 0.35 : 0.45),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/coin.png',
                              width: 12,
                              height: 12,
                            ),
                            const SizedBox(width: 3.5),
                            Text(
                              _formatNumber(product.coinPrice),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (product.mrp > 0) ...[
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '₹${_formatNumber(product.mrp)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      if (product.mrp > 0 &&
                          product.mrp > product.coinPrice) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: isDark ? 0.22 : 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'SAVE',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF059669),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                      if (!showAddToCart) ...[
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: textSecondary,
                        ),
                      ],
                    ],
                  ),
                  if (showAddToCart) ...[
                    const SizedBox(height: 8),
                    BlocBuilder<CartBloc, CartState>(
                      builder: (context, cartState) {
                        final primaryColor = Theme.of(
                          context,
                        ).colorScheme.primary;
                        final cartItem = cartState.cart?.items
                            .where((i) => i.productId == product.id)
                            .firstOrNull;
                        final inCart = cartItem != null;

                        if (inCart) {
                          final currentQty = cartItem.quantity;
                          return Container(
                            height: 31,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [primaryColor, AppColor.primaryPink],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () {
                                    if (currentQty > 1) {
                                      context.read<CartBloc>().add(
                                        CartItemQuantityUpdated(
                                          cartItemId: cartItem.id,
                                          quantity: currentQty - 1,
                                        ),
                                      );
                                    } else {
                                      context.read<CartBloc>().add(
                                        CartItemRemoveRequested(cartItem.id),
                                      );
                                      AppSnackBar.showInfo(
                                        context,
                                        '${product.name} removed from cart',
                                      );
                                    }
                                  },
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(10),
                                  ),
                                  child: const SizedBox(
                                    width: 30,
                                    height: 31,
                                    child: Center(
                                      child: Icon(
                                        Icons.remove_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  '$currentQty',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    final maxQ = product.maxPurchaseQuantity;
                                    if (maxQ != null && currentQty >= maxQ) {
                                      AppSnackBar.showError(
                                        context,
                                        'Maximum limit of $maxQ reached',
                                      );
                                      return;
                                    }
                                    final renderBox = context.findRenderObject() as RenderBox?;
                                    final pos = renderBox != null && renderBox.hasSize
                                        ? renderBox.localToGlobal(Offset(renderBox.size.width / 2, renderBox.size.height - 20))
                                        : null;
                                    StoreCoinBurstOverlay.show(context, position: pos);
                                    context.read<CartBloc>().add(
                                      CartItemQuantityUpdated(
                                        cartItemId: cartItem.id,
                                        quantity: currentQty + 1,
                                      ),
                                    );
                                  },
                                  borderRadius: const BorderRadius.horizontal(
                                    right: Radius.circular(10),
                                  ),
                                  child: const SizedBox(
                                    width: 30,
                                    height: 31,
                                    child: Center(
                                      child: Icon(
                                        Icons.add_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return SizedBox(
                          width: double.infinity,
                          height: 31,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              if (product.variants.length > 1) {
                                WishlistVariantPickerSheet.show(
                                  context,
                                  product: product,
                                );
                              } else {
                                final renderBox = context.findRenderObject() as RenderBox?;
                                final pos = renderBox != null && renderBox.hasSize
                                    ? renderBox.localToGlobal(Offset(renderBox.size.width / 2, renderBox.size.height - 20))
                                    : null;
                                StoreCoinBurstOverlay.show(context, position: pos);
                                final vId = product.variants.isNotEmpty
                                    ? product.variants.first.id
                                    : null;
                                final qty = product.minPurchaseQuantity > 0
                                    ? product.minPurchaseQuantity
                                    : 1;
                                context.read<CartBloc>().add(
                                  CartItemAddRequested(
                                    productId: product.id,
                                    variantId: vId,
                                    quantity: qty,
                                  ),
                                );
                                AppSnackBar.showSuccess(
                                  context,
                                  '${product.name} added to cart',
                                );
                              }
                            },
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_shopping_cart_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Add',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
