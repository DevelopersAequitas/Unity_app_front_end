import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/cart/cart_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../widgets/cart_coin_progress_bar.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary_card.dart';
import '../widgets/empty_cart_view.dart';
import '../widgets/insufficient_coins_dialog.dart';
import '../widgets/store_skeleton_loader.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(const CartFetchRequested());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          final err = state.errorMessage!;
          final lower = err.toLowerCase();
          if (lower.contains('insufficient') ||
              lower.contains('not enough') ||
              lower.contains('shortfall') ||
              lower.contains('coin') ||
              lower.contains('minimum balance')) {
            InsufficientCoinsDialog.show(context, message: err);
          } else if (lower.contains('quantity') || lower.contains('units')) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        err,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFFF59E0B),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          } else {
            AppSnackBar.showError(context, err, bottomMargin: 110);
          }
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              final count = state.cart?.totalQuantity ?? 0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 20, color: textPri),
                  const SizedBox(width: 8),
                  Text(
                    count > 0 ? 'My Cart ($count)' : 'My Cart',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w500,
                      color: textPri,
                    ),
                  ),
                ],
              );
            },
          ),
          backgroundColor: cardBg,
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: textPri,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: border),
          ),
        ),
        body: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state.status == CartStatus.loading && state.cart == null)
              return const Padding(
                padding: EdgeInsets.all(16),
                child: StoreSkeletonLoader(),
              );
            final cart = state.cart;
            if (cart == null || cart.isEmpty)
              return EmptyCartView(
                onBrowseCatalog: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pushNamed(AppRoutes.productList);
                },
              );

            final storeHome = context.watch<StoreHomeBloc>().state;
            final userCoins =
                storeHome.data?.wallet?.balance ??
                storeHome.data?.config.coinBalance ??
                0;
            final minReq = storeHome.data?.config.minMemberCoinsToBuy ?? 0;
            final minOrderCoins = storeHome.data?.config.minOrderCoins ?? 0;
            final freeDeliveryCoins =
                storeHome.data?.config.freeDeliveryCoinsThreshold ?? 0;

            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<CartBloc>().add(const CartFetchRequested()),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CartCoinProgressBar(
                    subtotalCoins: cart.subtotalCoins,
                    minOrderCoins: minOrderCoins,
                    freeDeliveryCoins: freeDeliveryCoins,
                    userCoins: userCoins,
                    minWalletCoinsRequired: minReq,
                    onBrowseMore: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pushNamed(AppRoutes.productList);
                    },
                  ),
                  if (cart.hasMembership)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryBlue.withValues(
                          alpha: isDark ? 0.15 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColor.primaryBlue.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 18,
                            color: AppColor.primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Digital VIP Plan: Extends your existing membership validity instantly upon checkout.',
                              style: TextStyle(
                                fontSize: 12,
                                color: textPri,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ...cart.items.map(
                    (item) => CartItemTile(
                      key: ValueKey(item.id),
                      item: item,
                      onQuantityChanged: (q) => context.read<CartBloc>().add(
                        CartItemQuantityUpdated(
                          cartItemId: item.id,
                          quantity: q,
                        ),
                      ),
                      onRemove: () => context.read<CartBloc>().add(
                        CartItemRemoveRequested(item.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shield_outlined, size: 13, color: textSec),
                      const SizedBox(width: 5),
                      Text(
                        '100% Verified Merchandise • Quality Guaranteed',
                        style: TextStyle(fontSize: 11, color: textSec),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            final cart = state.cart;
            if (cart == null || cart.isEmpty) return const SizedBox.shrink();
            final storeHome = context.watch<StoreHomeBloc>().state;
            final userCoins =
                storeHome.data?.wallet?.balance ??
                storeHome.data?.config.coinBalance ??
                0;
            final minReq = storeHome.data?.config.minMemberCoinsToBuy ?? 0;
            final minOrderCoins = storeHome.data?.config.minOrderCoins ?? 0;

            return CartSummaryCard(
              totalQuantity: cart.totalQuantity,
              subtotalCoins: cart.subtotalCoins,
              isLoading: state.isUpdatingItem,
              isMembershipOnly: cart.isMembershipOnly,
              onCheckout: () {
                if (minOrderCoins > 0 && cart.subtotalCoins < minOrderCoins) {
                  AppSnackBar.showError(
                    context,
                    'Your order must contain products worth at least $minOrderCoins coins. Please add more products to continue.',
                    bottomMargin: 110,
                  );
                  return;
                }
                if (minReq > 0 && userCoins < minReq) {
                  InsufficientCoinsDialog.show(
                    context,
                    message:
                        'You must have a minimum balance of $minReq coins to purchase products from Peers Store. Your current balance is $userCoins coins.',
                  );
                  return;
                }
                Navigator.of(context).pushNamed(AppRoutes.storeCheckout);
              },
            );
          },
        ),
      ),
    );
  }
}
