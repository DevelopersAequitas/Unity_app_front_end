import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_category_entity.dart';

class StoreCategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String iconUrl;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;
  final int productsCount;

  const StoreCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.iconUrl,
    required this.imageUrl,
    required this.displayOrder,
    required this.isActive,
    required this.productsCount,
  });

  factory StoreCategoryModel.fromJson(Map<String, dynamic> json) {
    String extractIcon() {
      for (final k in ['icon_url', 'icon', 'image_url', 'image']) {
        final val = json[k];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString().trim();
        }
      }
      return '';
    }

    String extractImage() {
      for (final k in ['image_url', 'image', 'cover_image', 'banner_url', 'banner']) {
        final val = json[k];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString().trim();
        }
      }
      return '';
    }

    return StoreCategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconUrl: MediaUrlUtils.resolve(extractIcon()),
      imageUrl: MediaUrlUtils.resolve(extractImage()),
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] != false,
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
    );
  }

  StoreCategoryEntity toEntity() {
    return StoreCategoryEntity(
      id: id,
      name: name,
      slug: slug,
      description: description,
      iconUrl: iconUrl,
      imageUrl: imageUrl,
      displayOrder: displayOrder,
      isActive: isActive,
      productsCount: productsCount,
    );
  }
}
