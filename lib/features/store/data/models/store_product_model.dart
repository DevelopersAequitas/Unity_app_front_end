import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_product_entity.dart';

class ProductVariantModel {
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

  const ProductVariantModel({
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

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      coinPrice: (json['coin_price'] as num?)?.toInt() ??
          (json['unit_coin_price'] as num?)?.toInt() ??
          (json['coins'] as num?)?.toInt() ??
          (json['price'] as num?)?.toInt() ??
          int.tryParse(json['coin_price']?.toString() ?? '') ??
          int.tryParse(json['price']?.toString() ?? '') ??
          0,
      mrp: (json['mrp'] as num?)?.toInt() ?? 0,
      stockQty: (json['stock_qty'] as num?)?.toInt() ?? 0,
      reservedQty: (json['reserved_qty'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] != false,
      attributes: (json['attributes'] is Map)
          ? Map<String, dynamic>.from(json['attributes'] as Map)
          : {},
    );
  }

  ProductVariantEntity toEntity() {
    return ProductVariantEntity(
      id: id,
      productId: productId,
      name: name,
      sku: sku,
      coinPrice: coinPrice,
      mrp: mrp,
      stockQty: stockQty,
      reservedQty: reservedQty,
      isActive: isActive,
      attributes: attributes,
    );
  }
}

class ProductImageModel {
  final String id;
  final String imageUrl;
  final bool isPrimary;
  final int displayOrder;

  const ProductImageModel({
    required this.id,
    required this.imageUrl,
    this.isPrimary = false,
    this.displayOrder = 0,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    String extractUrl() {
      final keys = [
        'image_url',
        'url',
        'path',
        'image',
        'file_url',
        'file_path',
        'banner_image',
        'banner_url',
        'banner',
        'cover_image',
        'thumbnail_url',
        'thumbnail',
        'photo_url',
        'photo',
        'media_url',
        'src',
        'original_url',
      ];
      for (final k in keys) {
        final val = json[k];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString().trim();
        }
      }
      return '';
    }

    final raw = extractUrl();
    return ProductImageModel(
      id: json['id']?.toString() ?? '',
      imageUrl: MediaUrlUtils.resolve(raw),
      isPrimary: json['is_primary'] == true || json['is_default'] == true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }

  ProductImageEntity toEntity() {
    return ProductImageEntity(
      id: id,
      imageUrl: imageUrl,
      isPrimary: isPrimary,
      displayOrder: displayOrder,
    );
  }
}

class StoreProductModel {
  final String id;
  final String name;
  final String slug;
  final String sku;
  final String type;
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
  final List<ProductImageModel> images;
  final List<ProductVariantModel> variants;
  final double averageRating;
  final int totalReviews;
  final int minPurchaseQuantity;
  final int? maxPurchaseQuantity;

  const StoreProductModel({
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

  factory StoreProductModel.fromJson(Map<String, dynamic> json) {
    // Category mapping
    String catId = json['category_id']?.toString() ?? '';
    String catName = '';
    if (json['category'] is Map) {
      final cat = Map<String, dynamic>.from(json['category'] as Map);
      catId = cat['id']?.toString() ?? catId;
      catName = cat['name']?.toString() ?? '';
    }

    // Images: Parse robustly from primary_image, images list, and direct image keys
    final List<ProductImageModel> parsedImages = [];

    void addUrlIfValid(String rawUrl, {bool isPrimary = false, String id = ''}) {
      final resolved = MediaUrlUtils.resolve(rawUrl);
      if (resolved.isNotEmpty && !parsedImages.any((img) => img.imageUrl == resolved)) {
        parsedImages.add(ProductImageModel(
          id: id.isNotEmpty ? id : 'img_${parsedImages.length}',
          imageUrl: resolved,
          isPrimary: isPrimary || parsedImages.isEmpty,
        ));
      }
    }

    // 1. Primary image object or string
    final primaryImg = json['primary_image'];
    if (primaryImg is Map) {
      final model = ProductImageModel.fromJson(Map<String, dynamic>.from(primaryImg));
      if (model.imageUrl.isNotEmpty) {
        parsedImages.add(ProductImageModel(
          id: model.id,
          imageUrl: model.imageUrl,
          isPrimary: true,
          displayOrder: model.displayOrder,
        ));
      }
    } else if (primaryImg is String && primaryImg.trim().isNotEmpty) {
      addUrlIfValid(primaryImg.trim(), isPrimary: true);
    }

    // 2. Images list (maps or strings)
    final rawImages = json['images'];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map) {
          final model = ProductImageModel.fromJson(Map<String, dynamic>.from(item));
          if (model.imageUrl.isNotEmpty && !parsedImages.any((img) => img.imageUrl == model.imageUrl)) {
            parsedImages.add(model);
          }
        } else if (item is String && item.trim().isNotEmpty) {
          addUrlIfValid(item.trim());
        }
      }
    }

    // 3. Fallback to direct keys on product json (banner, image, cover, thumbnail, etc.)
    final directKeys = [
      'image_url',
      'image',
      'banner_image',
      'banner_url',
      'banner',
      'cover_image',
      'thumbnail_url',
      'thumbnail',
      'photo_url',
      'photo',
      'media_url',
    ];
    for (final k in directKeys) {
      final val = json[k];
      if (val is String && val.trim().isNotEmpty) {
        addUrlIfValid(val.trim());
      } else if (val is Map) {
        final model = ProductImageModel.fromJson(Map<String, dynamic>.from(val));
        if (model.imageUrl.isNotEmpty && !parsedImages.any((img) => img.imageUrl == model.imageUrl)) {
          parsedImages.add(model);
        }
      }
    }

    // Variants
    final rawVariants = json['variants'];
    List<ProductVariantModel> parsedVariants = [];
    if (rawVariants is List) {
      parsedVariants = rawVariants
          .whereType<Map>()
          .map((m) => ProductVariantModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    // Reviews
    double rating = 0.0;
    int reviewsCount = 0;
    if (json['reviews_summary'] is Map) {
      final rev = Map<String, dynamic>.from(json['reviews_summary'] as Map);
      rating = (rev['average_rating'] as num?)?.toDouble() ?? 0.0;
      reviewsCount = (rev['total_reviews'] as num?)?.toInt() ?? 0;
    }

    // Delivery modes
    List<String> modes = [];
    if (json['delivery_modes'] is List) {
      modes = (json['delivery_modes'] as List)
          .map((e) => e.toString())
          .toList();
    } else {
      modes = ['DELIVERY'];
    }

    int parsedCoinPrice = (json['coin_price'] as num?)?.toInt() ??
        (json['min_coin_price'] as num?)?.toInt() ??
        (json['coins'] as num?)?.toInt() ??
        (json['price'] as num?)?.toInt() ??
        int.tryParse(json['coin_price']?.toString() ?? '') ??
        int.tryParse(json['price']?.toString() ?? '') ??
        0;

    if (parsedVariants.isNotEmpty) {
      final validVariantPrices = parsedVariants
          .where((v) => v.coinPrice > 0)
          .map((v) => v.coinPrice)
          .toList();
      if (validVariantPrices.isNotEmpty) {
        final minVariantPrice = validVariantPrices.reduce((a, b) => a < b ? a : b);
        if (parsedCoinPrice <= 0) {
          parsedCoinPrice = minVariantPrice;
        }
      }
      if (parsedCoinPrice > 0) {
        parsedVariants = parsedVariants.map((v) {
          if (v.coinPrice <= 0) {
            return ProductVariantModel(
              id: v.id,
              productId: v.productId,
              name: v.name,
              sku: v.sku,
              coinPrice: parsedCoinPrice,
              mrp: v.mrp > 0 ? v.mrp : ((json['mrp'] as num?)?.toInt() ?? 0),
              stockQty: v.stockQty,
              reservedQty: v.reservedQty,
              isActive: v.isActive,
              attributes: v.attributes,
            );
          }
          return v;
        }).toList();
      }
    }

    return StoreProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      type: json['type']?.toString() ?? 'PHYSICAL',
      categoryId: catId,
      categoryName: catName,
      coinPrice: parsedCoinPrice,
      mrp: (json['mrp'] as num?)?.toInt() ?? 0,
      shortDescription: json['short_description']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isFeatured: json['is_featured'] == true,
      isActive: json['is_active'] != false,
      stockQty: (json['stock_qty'] as num?)?.toInt() ?? 0,
      deliveryModes: modes,
      returnAllowed: json['return_allowed'] != false &&
          json['customised'] != true &&
          json['is_customized'] != true &&
          json['is_customised'] != true &&
          (json['type']?.toString().toUpperCase() != 'DIGITAL'),
      returnWindowDays: (json['return_window_days'] as num?)?.toInt() ?? 7,
      images: parsedImages,
      variants: parsedVariants,
      averageRating: rating,
      totalReviews: reviewsCount,
      minPurchaseQuantity: (json['min_quantity_per_order'] as num?)?.toInt() ??
          (json['min_purchase_quantity'] as num?)?.toInt() ??
          (json['min_quantity'] as num?)?.toInt() ??
          (json['min_order_quantity'] as num?)?.toInt() ??
          (json['min_order_qty'] as num?)?.toInt() ??
          1,
      maxPurchaseQuantity: (json['max_quantity_per_order'] as num?)?.toInt() ??
          (json['max_purchase_quantity'] as num?)?.toInt() ??
          (json['max_quantity'] as num?)?.toInt() ??
          (json['max_order_quantity'] as num?)?.toInt() ??
          (json['max_order_qty'] as num?)?.toInt(),
    );
  }

  StoreProductEntity toEntity() {
    return StoreProductEntity(
      id: id,
      name: name,
      slug: slug,
      sku: sku,
      type: type,
      categoryId: categoryId,
      categoryName: categoryName,
      coinPrice: coinPrice,
      mrp: mrp,
      shortDescription: shortDescription,
      description: description,
      isFeatured: isFeatured,
      isActive: isActive,
      stockQty: stockQty,
      deliveryModes: deliveryModes,
      returnAllowed: returnAllowed,
      returnWindowDays: returnWindowDays,
      images: images.map((i) => i.toEntity()).toList(),
      variants: variants.map((v) => v.toEntity()).toList(),
      averageRating: averageRating,
      totalReviews: totalReviews,
      minPurchaseQuantity: minPurchaseQuantity,
      maxPurchaseQuantity: maxPurchaseQuantity,
    );
  }
}
