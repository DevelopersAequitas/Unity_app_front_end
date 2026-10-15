import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_product_entity.dart';
import 'product_image_gallery_dialog.dart';

class ProductDetailImageCarousel extends StatefulWidget {
  final List<ProductImageEntity> images;
  final String productName;
  final String fallbackImageUrl;

  const ProductDetailImageCarousel({
    super.key,
    required this.images,
    required this.productName,
    this.fallbackImageUrl = '',
  });

  @override
  State<ProductDetailImageCarousel> createState() => _ProductDetailImageCarouselState();
}

class _ProductDetailImageCarouselState extends State<ProductDetailImageCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    final urls = widget.images.map((img) => img.imageUrl).where((u) => u.trim().isNotEmpty).toList();
    if (urls.isEmpty && widget.fallbackImageUrl.isNotEmpty) urls.add(widget.fallbackImageUrl);

    if (urls.isEmpty) {
      return Container(
        height: 280,
        color: isDark ? AppColor.darkSurface : const Color(0xFFF8FAFC),
        child: const Center(child: Icon(Icons.image_outlined, size: 52, color: Colors.grey)),
      );
    }

    void openGallery(int index) {
      ProductImageGalleryDialog.show(context, imageUrls: urls, initialIndex: index, title: widget.productName);
    }

    return Stack(
      children: [
        Container(
          height: 310,
          width: double.infinity,
          color: isDark ? AppColor.darkSurface : const Color(0xFFF8FAFC),
          child: PageView.builder(
            itemCount: urls.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => openGallery(index),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CachedNetworkImage(
                    imageUrl: urls[index],
                    fit: BoxFit.contain,
                    httpHeaders: MediaUrlUtils.authHeaders,
                    placeholder: (context, url) => Center(child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary)),
                    errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image_rounded, size: 48, color: Colors.grey)),
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
          bottom: 12,
          right: 14,
          child: GestureDetector(
            onTap: () => openGallery(_currentIndex),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? Colors.black.withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in_rounded, size: 14, color: textPrimary),
                  const SizedBox(width: 4),
                  Text(urls.length > 1 ? '${_currentIndex + 1}/${urls.length}' : 'Tap to expand', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textPrimary)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
