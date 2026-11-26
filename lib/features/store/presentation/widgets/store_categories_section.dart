import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_category_entity.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/store_home/store_home_bloc.dart';
import 'store_default_categories.dart';

/// Amazon & Flipkart style Circular Product Cutout Bubbles.
/// The image fills the entire round circle edge-to-edge with zero gaps/white spaces.
class StoreCategoriesSection extends StatelessWidget {
  final List<StoreCategoryEntity> categories;
  final ValueChanged<StoreCategoryEntity> onCategoryTap;
  final VoidCallback? onSeeAllTap;

  const StoreCategoriesSection({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    this.onSeeAllTap,
  });

  Map<String, String>? _resolveHeaders(String url) {
    if (url.contains('/api/v1/files/') || url.contains('/api/files/')) {
      return MediaUrlUtils.authHeaders;
    }
    return null;
  }

  /// Clean, concise 1-word label like Amazon & Flipkart (e.g. "Apparel", "Drinkware").
  static String _cleanName(String raw) {
    if (raw.contains('&')) {
      return raw.split('&').first.trim();
    }
    if (raw.contains('/')) {
      return raw.split('/').first.trim();
    }
    return raw.trim();
  }

  /// Find a real product image from the store catalog to use as the cutout
  /// photo if the category entity doesn't have an explicit image.
  String _resolveCutoutImageUrl(
    StoreCategoryEntity cat,
    List<StoreProductEntity> allProducts,
  ) {
    final direct = cat.imageUrl.isNotEmpty ? cat.imageUrl : cat.iconUrl;
    if (direct.isNotEmpty) {
      final resolved = MediaUrlUtils.resolve(direct);
      if (resolved.isNotEmpty) return resolved;
    }

    final catSlug = cat.slug.toLowerCase().trim();
    final catName = cat.name.toLowerCase().trim();
    final shortName = _cleanName(cat.name).toLowerCase();

    for (final p in allProducts) {
      final pCatId = p.categoryId.toLowerCase().trim();
      final pCatName = p.categoryName.toLowerCase().trim();
      final pName = p.name.toLowerCase();

      final matches = (cat.id.isNotEmpty && pCatId == cat.id.toLowerCase()) ||
          (catSlug.isNotEmpty && pCatName.contains(catSlug)) ||
          pCatName.contains(shortName) ||
          pName.contains(shortName);

      if (matches && p.primaryImageUrl.isNotEmpty) {
        final resolved = MediaUrlUtils.resolve(p.primaryImageUrl);
        if (resolved.isNotEmpty) return resolved;
      }
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final list = categories.isNotEmpty
        ? categories
        : StoreDefaultCategories.fallbackCategories;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final primaryColor = Theme.of(context).colorScheme.primary;

    // Pull products to extract real product photo cutouts
    final homeState = context.watch<StoreHomeBloc>().state;
    final allProducts = homeState.data?.safeAllProducts.isNotEmpty == true
        ? homeState.data!.safeAllProducts
        : (homeState.data?.featuredProducts ?? []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: isDark ? 0.20 : 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.grid_view_rounded,
                      size: 15,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Explore Categories',
                    style: AppTypography.titleMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              if (onSeeAllTap != null)
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSeeAllTap!();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      children: [
                        Text(
                          'View all',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Edge-to-Edge Circular Cutout Bubble Row
        SizedBox(
          height: 104,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: list.length + (onSeeAllTap != null ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              // Bubble 0: "All Items" Bubble
              if (onSeeAllTap != null && index == 0) {
                return _buildBubbleItem(
                  context: context,
                  isDark: isDark,
                  primaryColor: primaryColor,
                  textPrimary: textPrimary,
                  label: 'All Items',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSeeAllTap!();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                const Color(0xFF1E2B4A),
                                const Color(0xFF141D33),
                              ]
                            : [
                                const Color(0xFFEFF6FF),
                                const Color(0xFFDBEAFE),
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 24,
                        color: primaryColor,
                      ),
                    ),
                  ),
                );
              }

              final catIndex = onSeeAllTap != null ? index - 1 : index;
              final cat = list[catIndex];
              final cutoutUrl = _resolveCutoutImageUrl(cat, allProducts);
              final catIcon = StoreDefaultCategories.getCategoryIcon(
                cat.slug.isNotEmpty ? cat.slug : cat.name,
              );
              final label = cat.name;

              return _buildBubbleItem(
                context: context,
                isDark: isDark,
                primaryColor: primaryColor,
                textPrimary: textPrimary,
                label: label,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onCategoryTap(cat);
                },
                child: cutoutUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: cutoutUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        httpHeaders: _resolveHeaders(cutoutUrl),
                        placeholder: (_, __) => Container(
                          color: isDark
                              ? const Color(0xFF1E222D)
                              : const Color(0xFFF1F5F9),
                          child: Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => _buildFallbackIcon(
                          catIcon,
                          primaryColor,
                          isDark,
                        ),
                      )
                    : _buildFallbackIcon(catIcon, primaryColor, isDark),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackIcon(IconData icon, Color primaryColor, bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF1E222D) : const Color(0xFFF1F5F9),
      child: Center(
        child: SvgPicture.asset(
          'assets/icons-svg/peers_store_2d.svg',
          width: 36,
          height: 36,
          fit: BoxFit.contain,
          placeholderBuilder: (_) => Icon(
            icon,
            size: 24,
            color: primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildBubbleItem({
    required BuildContext context,
    required bool isDark,
    required Color primaryColor,
    required Color textPrimary,
    required String label,
    required VoidCallback onTap,
    required Widget child,
  }) {
    final bubbleBg = isDark ? const Color(0xFF1E222D) : const Color(0xFFF8FAFC);
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.12) : const Color(0xFFE2E8F0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(35),
      child: SizedBox(
        width: 74,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circular Bubble - Edge to edge fit, NO white margins/padding
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bubbleBg,
                border: Border.all(
                  color: borderColor,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.35 : 0.06,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: SizedBox.expand(
                  child: child,
                ),
              ),
            ),

            const SizedBox(height: 5),

            // 2-line reserved height text so long titles are 100% visible
            SizedBox(
              height: 30,
              child: Center(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                    height: 1.2,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
