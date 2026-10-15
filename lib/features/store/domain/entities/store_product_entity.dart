import 'package:equatable/equatable.dart';

class ProductVariantEntity extends Equatable {
  final String id;
  final String productId;
  final String name;
  final String sku;
  final int coinPrice;
  final int mrp;
  final int stockQty;
  final int reservedQty;
  final bool isActive;
  final Map<String, dynamic> attributes;

  const ProductVariantEntity({
    required this.id,
    required this.productId,
    required this.name,
    required this.sku,
    required this.coinPrice,
    required this.mrp,
    required this.stockQty,
    required this.reservedQty,
    required this.isActive,
    required this.attributes,
  });

  int get availableQty => (stockQty - reservedQty).clamp(0, 999999);

  @override
  List<Object?> get props => [
        id,
        productId,
        name,
        sku,
        coinPrice,
        mrp,
        stockQty,
        reservedQty,
        isActive,
        attributes,
      ];
}

class ProductImageEntity extends Equatable {
  final String id;
  final String imageUrl;
  final bool isPrimary;
  final int displayOrder;

  const ProductImageEntity({
    required this.id,
    required this.imageUrl,
    this.isPrimary = false,
    this.displayOrder = 0,
  });

  @override
  List<Object?> get props => [id, imageUrl, isPrimary, displayOrder];
}

class StoreProductEntity extends Equatable {
  final String id;
  final String name;
  final String slug;
  final String sku;
  final String type; // PHYSICAL or DIGITAL
  final String categoryId;
  final String categoryName;
  final int coinPrice;
  final int mrp;
  final String shortDescription;
  final String description;
  final bool isFeatured;
  final bool isActive;
  final int stockQty;
  final List<String> deliveryModes;
  final bool returnAllowed;
  final int returnWindowDays;
  final List<ProductImageEntity> images;
  final List<ProductVariantEntity> variants;
  final double averageRating;
  final int totalReviews;
  final int minPurchaseQuantity;
  final int? maxPurchaseQuantity;

  const StoreProductEntity({
    required this.id,
    required this.name,
    required this.slug,
    required this.sku,
    required this.type,
    required this.categoryId,
    required this.categoryName,
    required this.coinPrice,
    required this.mrp,
    required this.shortDescription,
    this.description = '',
    required this.isFeatured,
    required this.isActive,
    required this.stockQty,
    required this.deliveryModes,
    required this.returnAllowed,
    this.returnWindowDays = 7,
    this.images = const [],
    this.variants = const [],
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.minPurchaseQuantity = 1,
    this.maxPurchaseQuantity,
  });

  String get primaryImageUrl {
    for (final img in images) {
      if (img.isPrimary && img.imageUrl.isNotEmpty) return img.imageUrl;
    }
    for (final img in images) {
      if (img.imageUrl.isNotEmpty) return img.imageUrl;
    }
    return '';
  }

  @override
  List<Object?> get props => [
        id,
        name,
        slug,
        sku,
        type,
        categoryId,
        categoryName,
        coinPrice,
        mrp,
        shortDescription,
        description,
        isFeatured,
        isActive,
        stockQty,
        deliveryModes,
        returnAllowed,
        returnWindowDays,
        images,
        variants,
        averageRating,
        totalReviews,
        minPurchaseQuantity,
        maxPurchaseQuantity,
      ];

  String? get brand => null;
}
