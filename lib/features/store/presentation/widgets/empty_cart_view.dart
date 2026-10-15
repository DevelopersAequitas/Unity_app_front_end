import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../screens/product_list_screen.dart';

class EmptyCartView extends StatelessWidget {
  final VoidCallback onBrowseCatalog;

  const EmptyCartView({super.key, required this.onBrowseCatalog});

  void _openCategory(BuildContext context, String? id, String name) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductListScreen(categoryId: id, categoryName: name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final primary = Theme.of(context).colorScheme.primary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;

    final storeCategories =
        context.watch<StoreHomeBloc>().state.data?.categories ?? [];
    final items = storeCategories.isNotEmpty
        ? storeCategories.take(5).map((c) => (c.id as String?, c.name)).toList()
        : const [
            (null, 'Apparel'),
            (null, 'Drinkware'),
            (null, 'VIP Plans'),
            (null, 'Merch'),
            (null, 'Accessories'),
          ];

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 64),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.08),
                  border: Border.all(
                    color: primary.withValues(alpha: 0.18),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    size: 40,
                    color: primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Your Cart is Empty',
                style: AppTypography.titleMedium.copyWith(
                  color: textPri,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You haven\'t added any merchandise yet. Explore our curated store and redeem your Unity Coins.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: textSec,
                  height: 1.4,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryPink.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    onBrowseCatalog();
                  },
                  icon: const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Explore Peers Store',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: AppColor.primaryPink,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Popular Categories',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textPri,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: items.map((item) {
                  final catId = item.$1;
                  final catName = item.$2;
                  return InkWell(
                    onTap: () => _openCategory(context, catId, catName),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 13,
                            color: AppColor.primaryPink,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            catName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: textPri,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
