import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_banner_entity.dart';

class StoreBannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String linkType;
  final String linkValue;
  final int displayOrder;
  final bool isActive;

  const StoreBannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.linkType,
    required this.linkValue,
    required this.displayOrder,
    required this.isActive,
  });

  factory StoreBannerModel.fromJson(Map<String, dynamic> json) {
    String extractUrl() {
      for (final k in ['image_url', 'image', 'banner', 'banner_url', 'url', 'cover_image']) {
        final val = json[k];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString().trim();
        }
      }
      return '';
    }

    return StoreBannerModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      imageUrl: MediaUrlUtils.resolve(extractUrl()),
      linkType: json['link_type']?.toString() ?? 'CATEGORY',
      linkValue: json['link_value']?.toString() ?? '',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] != false,
    );
  }

  StoreBannerEntity toEntity() {
    return StoreBannerEntity(
      id: id,
      title: title,
      subtitle: subtitle,
      imageUrl: imageUrl,
      linkType: linkType,
      linkValue: linkValue,
      displayOrder: displayOrder,
      isActive: isActive,
    );
  }
}
