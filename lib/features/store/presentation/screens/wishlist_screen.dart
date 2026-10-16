import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_state.dart';
import '../bloc/wishlist/store_wishlist_bloc.dart';
import '../bloc/wishlist/store_wishlist_event.dart';
import '../bloc/wishlist/store_wishlist_state.dart';
import '../widgets/wishlist_item_card.dart';
import 'product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('My Wishlist', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              final count = cartState.itemCount;
              return IconButton(
                icon: Badge(
                  backgroundColor: AppColor.primaryPink,
                  isLabelVisible: count > 0,
                  label: Text('$count', style: const TextStyle(fontSize: 10, color: Colors.white)),
                  child: Icon(Icons.shopping_bag_outlined, size: 22, color: textPrimary),
                ),
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.storeCart),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<CartBloc, CartState>(
            listenWhen: (prev, curr) => prev.errorMessage != curr.errorMessage || prev.successMessage != curr.successMessage,
            listener: (context, state) {
              if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
                AppSnackBar.showError(context, state.errorMessage!);
              } else if (state.successMessage != null && state.successMessage!.isNotEmpty) {
                AppSnackBar.showSuccess(context, state.successMessage!);
              }
            },
          ),
          BlocListener<StoreWishlistBloc, StoreWishlistState>(
            listenWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
            listener: (context, state) {
              if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
                AppSnackBar.showError(context, state.errorMessage!);
              }
            },
          ),
        ],
        child: BlocBuilder<StoreWishlistBloc, StoreWishlistState>(
          builder: (context, state) {
            final items = state.items;

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColor.primaryPink.withValues(alpha: isDark ? 0.15 : 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border_rounded, size: 54, color: AppColor.primaryPink),
                    ),
                    const SizedBox(height: 20),
                    Text('Your Wishlist is Empty', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
                    const SizedBox(height: 8),
                    Text(
                      'Save items you love here to easily find and purchase them anytime.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(color: textSecondary),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryPink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Explore Store', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<StoreWishlistBloc>().add(const StoreWishlistFetchRequested());
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 4),
                  child: Text(
                    '${items.length} ${items.length == 1 ? "item" : "items"} saved',
                    style: AppTypography.bodySmall.copyWith(color: textSecondary, fontWeight: FontWeight.w500),
                  ),
                ),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return WishlistItemCard(
                      product: item,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: item.id)),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    ),
    );
  }
}
