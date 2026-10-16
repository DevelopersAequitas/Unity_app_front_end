import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_state.dart';
import '../bloc/store_catalog/store_catalog_bloc.dart';
import '../bloc/store_catalog/store_catalog_event.dart';
import '../bloc/store_catalog/store_catalog_state.dart';
import '../bloc/wishlist/store_wishlist_bloc.dart';
import '../bloc/wishlist/store_wishlist_state.dart';
import '../widgets/store_catalog_skeleton_grid.dart';
import '../widgets/store_catalog_sort_bar.dart';
import '../widgets/store_product_card.dart';
import '../widgets/store_search_suggestions_bar.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  final String? categoryId;
  final String? categoryName;

  const ProductListScreen({super.key, this.categoryId, this.categoryName});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<StoreCatalogBloc>().add(StoreCatalogFetchRequested(categoryId: widget.categoryId, categoryName: widget.categoryName));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(String id) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: id)));
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.categoryName ?? 'Store Catalog';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(title, style: AppTypography.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.w500)),
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          BlocBuilder<StoreWishlistBloc, StoreWishlistState>(
            builder: (context, s) => IconButton(
              icon: Badge(backgroundColor: AppColor.primaryPink, isLabelVisible: s.itemCount > 0, label: Text('${s.itemCount}', style: const TextStyle(fontSize: 10, color: Colors.white)), child: Icon(Icons.favorite_border_rounded, size: 22, color: textPrimary)),
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.storeWishlist),
            ),
          ),
          BlocBuilder<CartBloc, CartState>(
            builder: (context, c) => IconButton(
              icon: Badge(backgroundColor: AppColor.primaryPink, isLabelVisible: c.itemCount > 0, label: Text('${c.itemCount}', style: const TextStyle(fontSize: 10, color: Colors.white)), child: Icon(Icons.shopping_bag_outlined, size: 22, color: textPrimary)),
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.storeCart),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10), blurRadius: 10, offset: const Offset(0, 2))],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search products by name...',
                  hintStyle: AppTypography.bodySmall.copyWith(color: textSecondary),
                  prefixIcon: Icon(Icons.search_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, size: 18, color: textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            FocusScope.of(context).unfocus();
                            setState(() {});
                            context.read<StoreCatalogBloc>().add(const StoreCatalogSearchChanged(''));
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  filled: true,
                  fillColor: isDark ? cardBg.withValues(alpha: 0.8) : cardBg,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5)),
                ),
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                onChanged: (val) {
                  setState(() {});
                  context.read<StoreCatalogBloc>().add(StoreCatalogSearchChanged(val));
                },
              ),
            ),
          ),
          if (_searchController.text.isEmpty)
            StoreSearchSuggestionsBar(
              onTagSelected: (tag) {
                _searchController.text = tag;
                FocusScope.of(context).unfocus();
                setState(() {});
                context.read<StoreCatalogBloc>().add(StoreCatalogSearchChanged(tag));
              },
            ),
          const StoreCatalogSortBar(),
          Expanded(
            child: BlocBuilder<StoreCatalogBloc, StoreCatalogState>(
              builder: (context, state) {
                if (state.status == StoreCatalogStatus.loading) return const StoreCatalogSkeletonGrid();
                if (state.status == StoreCatalogStatus.failure) {
                  return AppErrorView(
                    message: state.errorMessage ?? 'Failed to load products',
                    onRetry: () => context.read<StoreCatalogBloc>().add(StoreCatalogFetchRequested(categoryId: widget.categoryId, categoryName: widget.categoryName)),
                  );
                }
                if (state.products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle, shape: BoxShape.circle),
                            child: Icon(Icons.inventory_2_outlined, size: 36, color: textSecondary),
                          ),
                          const SizedBox(height: 16),
                          Text('No Products Found', style: AppTypography.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Text('Try searching for another keyword or check other categories', textAlign: TextAlign.center, style: AppTypography.bodySmall.copyWith(color: textSecondary)),
                        ],
                      ),
                    ),
                  );
                }

                final screenWidth = MediaQuery.of(context).size.width;
                final cols = screenWidth > 900 ? 4 : (screenWidth > 600 ? 3 : 2);
                final ratio = screenWidth < 360 ? 0.68 : 0.72;

                return RefreshIndicator(
                  onRefresh: () async => context.read<StoreCatalogBloc>().add(StoreCatalogFetchRequested(categoryId: widget.categoryId, categoryName: widget.categoryName)),
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      childAspectRatio: ratio,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: state.products.length,
                    itemBuilder: (context, index) {
                      final p = state.products[index];
                      return StoreProductCard(product: p, onTap: () => _openDetail(p.id));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
