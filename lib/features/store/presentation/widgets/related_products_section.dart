import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../screens/product_detail_screen.dart';

class RelatedProductsSection extends StatelessWidget {
  final StoreProductEntity currentProduct;

  const RelatedProductsSection({super.key, required this.currentProduct});

  @override
  Widget build(BuildContext context) {
    final storeHome = context.watch<StoreHomeBloc>().state;
    final allProducts = (storeHome.data?.safeAllProducts.isNotEmpty == true)
        ? storeHome.data!.safeAllProducts
        : (storeHome.data?.featuredProducts ?? []);
    final related = allProducts
        .where((p) => p.id != currentProduct.id)
        .take(4)
        .toList();

    if (related.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColor.primaryPink,
              ),
              const SizedBox(width: 6),
              Text(
                'You May Also Like',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: textPri,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 174,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: related.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = related[i];
              return InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(productId: item.id),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 130,
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                        child: Container(
                          height: 94,
                          width: 130,
                          color: isDark
                              ? AppColor.darkSurfaceSubtle
                              : AppColor.lightSurfaceSubtle,
                          child: item.primaryImageUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: item.primaryImageUrl,
                                  fit: BoxFit.cover,
                                  httpHeaders:
                                      (item.primaryImageUrl.contains(
                                            '/api/v1/files/',
                                          ) ||
                                          item.primaryImageUrl.contains(
                                            '/api/files/',
                                          ))
                                      ? MediaUrlUtils.authHeaders
                                      : null,
                                  errorWidget: (_, u, e) => const Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 28,
                                    color: Colors.grey,
                                  ),
                                )
                              : const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 28,
                                  color: Colors.grey,
                                ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textPri,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/coin.png',
                                  width: 13,
                                  height: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${item.coinPrice}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
