import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_category_entity.dart';
import 'store_default_categories.dart';

class StoreCategoriesSection extends StatelessWidget {
  final List<StoreCategoryEntity> categories;
  final ValueChanged<StoreCategoryEntity> onCategoryTap;
  final VoidCallback? onSeeAllTap;

  const StoreCategoriesSection({
    super.key, required this.categories, required this.onCategoryTap, this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final list = categories.isNotEmpty ? categories : StoreDefaultCategories.fallbackCategories;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textColor = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final iconColor = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.grid_view_rounded, size: 18, color: iconColor),
                  const SizedBox(width: 8),
                  Text('Explore Categories', style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.w500)),
                ],
              ),
              if (onSeeAllTap != null)
                GestureDetector(
                  onTap: onSeeAllTap,
                  child: Row(
                    children: [
                      Text('View all', style: TextStyle(color: iconColor, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(width: 3),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10, color: iconColor),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 108,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cat = list[index];
              final catIcon = StoreDefaultCategories.getCategoryIcon(cat.slug.isNotEmpty ? cat.slug : cat.name);
              return InkWell(
                onTap: () => onCategoryTap(cat),
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 84,
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.12) : borderColor, width: 1),
                          boxShadow: [BoxShadow(color: iconColor.withValues(alpha: isDark ? 0.08 : 0.04), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: (cat.imageUrl.isNotEmpty || cat.iconUrl.isNotEmpty)
                              ? CachedNetworkImage(
                                  imageUrl: cat.imageUrl.isNotEmpty ? cat.imageUrl : cat.iconUrl,
                                  fit: BoxFit.cover,
                                  httpHeaders: MediaUrlUtils.authHeaders,
                                  errorWidget: (_, url, err) => Center(child: Icon(catIcon, size: 24, color: iconColor)),
                                )
                              : Center(child: Icon(catIcon, size: 24, color: iconColor)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(cat.name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: AppTypography.bodySmall.copyWith(fontSize: 11, color: textColor, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
