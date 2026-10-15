import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../bloc/store_home/store_home_event.dart';
import '../bloc/store_home/store_home_state.dart';
import '../widgets/store_banners_carousel.dart';
import '../widgets/store_catalog_banner_card.dart';
import '../widgets/store_categories_section.dart';
import '../widgets/store_coin_header_card.dart';
import '../widgets/store_featured_section.dart';
import '../widgets/store_policies_menu_sheet.dart';
import '../widgets/store_policies_section.dart';
import '../widgets/store_skeleton_loader.dart';
import '../bloc/wishlist/store_wishlist_bloc.dart';
import '../bloc/wishlist/store_wishlist_state.dart';
import 'product_detail_screen.dart';
import 'product_list_screen.dart';

class StoreHomeScreen extends StatefulWidget {
  const StoreHomeScreen({super.key});

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<StoreHomeBloc>();
    if (bloc.state.status == StoreHomeStatus.initial) {
      bloc.add(const StoreHomeFetchRequested());
    } else {
      bloc.add(const StoreHomeRefreshRequested());
    }
  }

  Future<void> _openProductDetail(String productId) async {
    final bloc = context.read<StoreHomeBloc>();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: productId)));
    bloc.add(const StoreHomeRefreshRequested());
  }

  Future<void> _openProductList({String? categoryId, String? categoryName}) async {
    final bloc = context.read<StoreHomeBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductListScreen(categoryId: categoryId, categoryName: categoryName)),
    );
    bloc.add(const StoreHomeRefreshRequested());
  }

  void _openMembership() {
    final products = context.read<StoreHomeBloc>().state.data?.featuredProducts ?? [];
    final memberProduct = products.where((p) =>
        p.name.toLowerCase().contains('membership') ||
        p.categoryName.toLowerCase().contains('membership') ||
        p.type.toUpperCase() == 'MEMBERSHIP').firstOrNull;
    if (memberProduct != null) {
      _openProductDetail(memberProduct.id);
    } else {
      _openProductList(categoryName: 'Membership');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Peers Store', style: AppTypography.titleMedium.copyWith(color: textPrimary)),
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.shield_outlined, size: 21, color: textPrimary),
            tooltip: 'Policies & Trust',
            onPressed: () => StorePoliciesMenuSheet.show(context),
          ),
          IconButton(icon: Icon(Icons.receipt_long_outlined, size: 22, color: textPrimary), onPressed: () => Navigator.of(context).pushNamed(AppRoutes.myOrders)),
          BlocBuilder<StoreWishlistBloc, StoreWishlistState>(
            builder: (context, wishState) {
              final count = wishState.itemCount;
              return IconButton(
                icon: Badge(
                  backgroundColor: AppColor.primaryPink,
                  isLabelVisible: count > 0,
                  label: Text('$count', style: const TextStyle(fontSize: 10, color: Colors.white)),
                  child: Icon(Icons.favorite_border_rounded, size: 22, color: textPrimary),
                ),
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.storeWishlist),
              );
            },
          ),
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
      body: BlocBuilder<StoreHomeBloc, StoreHomeState>(
        builder: (context, state) {
          if (state.status == StoreHomeStatus.loading && state.data == null) {
            return const StoreSkeletonLoader();
          }
          if (state.status == StoreHomeStatus.failure && state.data == null) {
            return AppErrorView(
              message: state.errorMessage ?? 'Failed to load store',
              onRetry: () => context.read<StoreHomeBloc>().add(const StoreHomeRefreshRequested()),
            );
          }

          final data = state.data;
          if (data == null) return const SizedBox.shrink();

          return RefreshIndicator(
            onRefresh: () async => context.read<StoreHomeBloc>().add(const StoreHomeRefreshRequested()),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: StoreCoinHeaderCard(wallet: data.wallet, defaultCoinBalance: data.config.coinBalance),
                ),
                const SizedBox(height: 16),
                StoreBannersCarousel(
                  banners: data.banners,
                  onBannerTap: (b) {
                    if (b.linkType == 'CATEGORY') _openProductList(categoryId: b.linkValue);
                    if (b.linkType == 'PRODUCT') _openProductDetail(b.linkValue);
                    if (b.linkType == 'MEMBERSHIP') _openMembership();
                  },
                ),
                _sectionDivider(isDark),
                StoreCategoriesSection(
                  categories: data.categories,
                  onCategoryTap: (cat) => _openProductList(categoryId: cat.id, categoryName: cat.name),
                ),
                _sectionDivider(isDark),
                StoreFeaturedSection(
                  featuredProducts: data.featuredProducts,
                  onProductTap: (p) => _openProductDetail(p.id),
                  onSeeAllTap: () => _openProductList(),
                ),
                _sectionDivider(isDark),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: StoreCatalogBannerCard(onTap: _openProductList),
                ),
                _sectionDivider(isDark),
                const StorePoliciesSection(),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionDivider(bool isDark) {
    return Container(
      height: 8,
      margin: const EdgeInsets.symmetric(vertical: 20),
      color: isDark ? AppColor.darkBorder.withValues(alpha: 0.3) : const Color(0xFFF1F5F9),
    );
  }
}
