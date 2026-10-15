import 'package:equatable/equatable.dart';

class StoreBannerEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String linkType; // CATEGORY, PRODUCT, MEMBERSHIP, PROMOTION_PAGE
  final String linkValue;
  final int displayOrder;
  final bool isActive;

  const StoreBannerEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.linkType,
    required this.linkValue,
    required this.displayOrder,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        imageUrl,
        linkType,
        linkValue,
        displayOrder,
        isActive,
      ];

  String? get targetType => null;

  String? get targetId => null;
}
