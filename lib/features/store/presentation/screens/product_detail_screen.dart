import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/cart/cart_state.dart';
import '../bloc/product_detail/product_detail_bloc.dart';
import '../bloc/product_detail/product_detail_event.dart';
import '../bloc/product_detail/product_detail_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import 'package:flutter/services.dart';
import '../widgets/insufficient_coins_banner.dart';
import '../widgets/product_detail_image_carousel.dart';
import '../widgets/product_detail_info_section.dart';
import '../widgets/product_detail_skeleton_loader.dart';
import '../widgets/product_quantity_selector.dart';
import '../widgets/related_products_section.dart';
import '../widgets/store_coin_celebration.dart';
import '../widgets/store_wishlist_button.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedQuantity = 1;

  @override
  void initState() {
    super.initState();
    context.read<ProductDetailBloc>().add(ProductDetailFetchRequested(widget.productId));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Product Details', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPri)),
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: textPri), onPressed: () => Navigator.of(context).maybePop()),
        actions: [
          BlocBuilder<ProductDetailBloc, ProductDetailState>(builder: (context, s) => s.product != null ? StoreWishlistButton(product: s.product!, showBackground: false, size: 22) : const SizedBox.shrink()),
          BlocBuilder<CartBloc, CartState>(builder: (context, c) => IconButton(icon: Badge(backgroundColor: AppColor.primaryPink, isLabelVisible: c.itemCount > 0, label: Text('${c.itemCount}', style: const TextStyle(fontSize: 10, color: Colors.white)), child: Icon(Icons.shopping_bag_outlined, size: 22, color: textPri)), onPressed: () => Navigator.of(context).pushNamed(AppRoutes.storeCart))),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (context, state) {
          if (state.status == ProductDetailStatus.loading) return const ProductDetailSkeletonLoader();
          if (state.status == ProductDetailStatus.failure) {
            return AppErrorView(message: state.errorMessage ?? 'Failed to load product details', onRetry: () => context.read<ProductDetailBloc>().add(ProductDetailFetchRequested(widget.productId)));
          }
          final p = state.product;
          if (p == null) return const SizedBox.shrink();

          final inStock = state.isInStock;
          final price = state.effectivePrice;
          final storeHomeState = context.watch<StoreHomeBloc>().state;
          final userCoins = storeHomeState.data?.wallet?.balance ?? storeHomeState.data?.config.coinBalance ?? 0;
          final hasInsufficientCoins = userCoins > 0 && price > userCoins;
          final minQ = p.minPurchaseQuantity > 0 ? p.minPurchaseQuantity : 1;
          final effectiveQty = _selectedQuantity < minQ ? minQ : _selectedQuantity;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    ProductDetailImageCarousel(images: p.images, productName: p.name, fallbackImageUrl: p.primaryImageUrl),
                    if (hasInsufficientCoins) InsufficientCoinsBanner(coinsNeeded: price - userCoins),
                    ProductDetailInfoSection(
                      product: p,
                      inStock: inStock,
                      availableStock: state.availableStock,
                      effectivePrice: price,
                      selectedVariant: state.selectedVariant,
                      onVariantSelected: (v) => context.read<ProductDetailBloc>().add(ProductVariantSelected(v)),
                    ),
                    if (inStock)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: ProductQuantitySelector(quantity: effectiveQty, minQuantity: p.minPurchaseQuantity, maxQuantity: p.maxPurchaseQuantity, availableStock: state.availableStock, onChanged: (q) => setState(() => _selectedQuantity = q)),
                      ),
                    RelatedProductsSection(currentProduct: p),
                  ],
                ),
              ),
              BlocConsumer<CartBloc, CartState>(
                listener: (context, c) {
                  if (c.errorMessage?.isNotEmpty == true) {
                    final err = c.errorMessage!;
                    if (err.toLowerCase().contains('quantity') || err.toLowerCase().contains('units')) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Row(children: [
                          Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 15)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(err, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Colors.white, height: 1.25))),
                        ]),
                        backgroundColor: const Color(0xFFD97706),
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 76),
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ));
                    } else {
                      AppSnackBar.showError(context, err, bottomMargin: 80);
                    }
                  }
                  if (c.successMessage?.isNotEmpty == true) AppSnackBar.showSuccess(context, c.successMessage!, bottomMargin: 80);
                },
                builder: (context, cartState) {
                  final isBusy = cartState.isUpdatingItem;
                  final variantId = state.selectedVariant?.id ?? (p.variants.isNotEmpty ? p.variants.first.id : null);
                  final isInCart = cartState.cart?.items.any((item) => item.productId == p.id && (variantId == null || item.productVariantId == variantId || item.productVariantId.isEmpty)) ?? false;

                  return SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                      child: InkWell(
                        onTap: (!inStock || isBusy)
                            ? null
                            : () {
                                HapticFeedback.mediumImpact();
                                if (isInCart) {
                                  Navigator.of(context).pushNamed(AppRoutes.storeCart);
                                } else {
                                  final renderBox = context.findRenderObject() as RenderBox?;
                                  final pos = renderBox != null && renderBox.hasSize
                                      ? renderBox.localToGlobal(Offset(renderBox.size.width / 2, renderBox.size.height - 40))
                                      : null;
                                  StoreCoinBurstOverlay.show(context, position: pos);
                                  context.read<CartBloc>().add(CartItemAddRequested(productId: p.id, variantId: variantId, quantity: effectiveQty));
                                }
                              },
                        borderRadius: BorderRadius.circular(26),
                        child: Ink(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: inStock ? AppColor.brandGradient : null,
                            color: inStock ? null : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: inStock ? [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.38), blurRadius: 16, offset: const Offset(0, 5))] : null,
                          ),
                          child: Center(
                            child: isBusy
                                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (isInCart) ...[
                                            const Icon(Icons.shopping_bag_outlined, size: 18, color: Colors.white),
                                            const SizedBox(width: 8),
                                            const Text('Go to Cart', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white)),
                                            const SizedBox(width: 6),
                                            const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                                          ] else ...[
                                            if (inStock) ...[
                                              Image.asset('assets/images/coin.png', width: 20, height: 20),
                                              const SizedBox(width: 8),
                                            ],
                                            Text(
                                              inStock ? 'Add to Cart • $effectiveQty ${effectiveQty == 1 ? "Unit" : "Units"} • ${price * effectiveQty} Coins' : 'Out of Stock',
                                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
