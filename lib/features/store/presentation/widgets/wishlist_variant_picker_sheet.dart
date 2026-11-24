import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/wishlist/store_wishlist_bloc.dart';
import '../bloc/wishlist/store_wishlist_event.dart';
import 'product_detail_variant_selector.dart';
import 'product_quantity_selector.dart';

class WishlistVariantPickerSheet extends StatefulWidget {
  final StoreProductEntity product;

  const WishlistVariantPickerSheet({super.key, required this.product});

  static Future<void> show(BuildContext context, {required StoreProductEntity product}) =>
      showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => WishlistVariantPickerSheet(product: product));

  @override
  State<WishlistVariantPickerSheet> createState() => _WishlistVariantPickerSheetState();
}

class _WishlistVariantPickerSheetState extends State<WishlistVariantPickerSheet> {
  ProductVariantEntity? _selected;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.variants.isNotEmpty) _selected = widget.product.variants.first;
    _quantity = widget.product.minPurchaseQuantity > 0 ? widget.product.minPurchaseQuantity : 1;
  }

  void _confirmMove() {
    final vId = _selected?.id ?? (widget.product.variants.isNotEmpty ? widget.product.variants.first.id : null);
    final minQ = widget.product.minPurchaseQuantity > 0 ? widget.product.minPurchaseQuantity : 1;
    final qty = _quantity >= minQ ? _quantity : minQ;
    context.read<StoreWishlistBloc>().add(StoreWishlistRemoveRequested(widget.product.id));
    context.read<CartBloc>().add(CartItemAddRequested(productId: widget.product.id, variantId: vId, quantity: qty));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final p = widget.product;
    final price = _selected?.coinPrice ?? p.coinPrice;

    return Container(
      decoration: BoxDecoration(color: cardBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: math.max(
          MediaQuery.of(context).viewInsets.bottom,
          math.max(
            MediaQuery.viewPaddingOf(context).bottom,
            MediaQuery.paddingOf(context).bottom,
          ),
        ) + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 14),
          Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 54, height: 54, color: isDark ? Colors.black26 : const Color(0xFFF8FAFC),
                child: p.primaryImageUrl.isNotEmpty
                    ? CachedNetworkImage(imageUrl: p.primaryImageUrl, fit: BoxFit.cover, httpHeaders: MediaUrlUtils.authHeaders)
                    : Icon(Icons.shopping_bag_outlined, color: textSec),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPri)),
              const SizedBox(height: 4),
              Row(children: [
                Image.asset('assets/images/coin.png', width: 14, height: 14),
                const SizedBox(width: 4),
                Text('$price Coins', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFD97706))),
              ]),
            ])),
          ]),
          if (p.variants.isNotEmpty) ...[
            const SizedBox(height: 12),
            ProductDetailVariantSelector(variants: p.variants, selectedVariant: _selected, onVariantSelected: (v) => setState(() => _selected = v)),
          ],
          const SizedBox(height: 12),
          ProductQuantitySelector(
            quantity: _quantity,
            minQuantity: p.minPurchaseQuantity,
            maxQuantity: p.maxPurchaseQuantity,
            availableStock: _selected?.availableQty ?? p.stockQty,
            onChanged: (q) => setState(() => _quantity = q),
          ),
          const SizedBox(height: 18),
          Container(
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColor.brandGradient,
              borderRadius: BorderRadius.circular(23),
              boxShadow: [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: ElevatedButton(
              onPressed: _confirmMove,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23))),
              child: Text('Move to Cart • ${price * _quantity} Coins', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
