import 'dart:convert';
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

  factory ProductImageModel.fromJson(dynamic rawData) {
    if (rawData == null) {
      return const ProductImageModel(id: '', imageUrl: '');
    }

    if (rawData is String) {
      final trimmed = rawData.trim();
      final lower = trimmed.toLowerCase();
      if (trimmed.isEmpty ||
          lower == 'null' ||
          lower == 'undefined' ||
          lower == 'none' ||
          lower == 'nil' ||
          lower == 'false' ||
          lower == '{}' ||
          lower == '[]') {
        return const ProductImageModel(id: '', imageUrl: '');
      }

      // Check if it's a JSON-encoded array or object
      if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
          (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map) {
            return ProductImageModel.fromJson(decoded);
          }
          if (decoded is List && decoded.isNotEmpty) {
            return ProductImageModel.fromJson(decoded.first);
          }
        } catch (_) {}
      }

      // Check if comma-separated
      if (trimmed.contains(',') && !trimmed.startsWith('data:')) {
        final firstUrl = trimmed.split(',').first.trim();
        if (firstUrl.isNotEmpty) {
          return ProductImageModel(
            id: '',
            imageUrl: MediaUrlUtils.resolve(firstUrl),
          );
        }
      }

      return ProductImageModel(
        id: '',
        imageUrl: MediaUrlUtils.resolve(trimmed),
      );
    }

    if (rawData is! Map) {
      return const ProductImageModel(id: '', imageUrl: '');
    }
    final json = Map<String, dynamic>.from(rawData);

    String extractUrl() {
      final keys = [
        'image_url',
        'url',
        'path',
        'image',
        'file_url',
        'file_path',
        'primary_image_url',
        'featured_image_url',
        'featured_image',
        'main_image',
        'main_image_url',
        'banner_image',
        'banner_url',
        'banner',
        'cover_image',
        'cover',
        'thumbnail_url',
        'thumbnail',
        'photo_url',
        'photo',
        'picture_url',
        'picture',
        'media_url',
        'src',
        'source',
        'original_url',
        'file_id',
        'file',
        'filename',
        'file_name',
        'download_url',
        'location',
        'uri',
        'link',
        'full_url',
        's3_url',
        'direct_url',
        'storage_path',
        'key',
      ];
      for (final k in keys) {
        final val = json[k];
        if (val is String && val.trim().isNotEmpty) {
          final vTrim = val.trim();
          final vLower = vTrim.toLowerCase();
          if (vLower != 'null' && vLower != 'undefined' && vLower != 'none') {
            return vTrim;
          }
        }
        if (val is Map) {
          final nestedMap = Map<String, dynamic>.from(val);
          for (final nk in keys) {
            final nval = nestedMap[nk];
            if (nval is String && nval.trim().isNotEmpty) {
              final nvTrim = nval.trim();
              final nvLower = nvTrim.toLowerCase();
              if (nvLower != 'null' && nvLower != 'undefined' && nvLower != 'none') {
                return nvTrim;
              }
            }
          }
        }
      }

      for (final nestedKey in ['file', 'image', 'media', 'attachment', 'data', 'asset']) {
        if (json[nestedKey] is Map) {
          final nestedMap = Map<String, dynamic>.from(json[nestedKey] as Map);
          for (final nk in keys) {
            final nval = nestedMap[nk];
            if (nval is String && nval.trim().isNotEmpty) {
              final nvTrim = nval.trim();
              final nvLower = nvTrim.toLowerCase();
              if (nvLower != 'null' && nvLower != 'undefined' && nvLower != 'none') {
                return nvTrim;
              }
            }
          }
        }
      }

      final rawId = json['id']?.toString() ?? '';
      if (RegExp(r'^[a-fA-F0-9-]{20,}$').hasMatch(rawId)) {
        return rawId;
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

    // Images: Parse robustly from all backend shapes (maps, strings, lists, variants, nested metadata)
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

    void handleImageCandidate(dynamic candidate, {bool isPrimary = false}) {
      if (candidate == null) return;
      if (candidate is Map) {
        final model = ProductImageModel.fromJson(Map<String, dynamic>.from(candidate));
        if (model.imageUrl.isNotEmpty && !parsedImages.any((img) => img.imageUrl == model.imageUrl)) {
          parsedImages.add(ProductImageModel(
            id: model.id.isNotEmpty ? model.id : 'img_${parsedImages.length}',
            imageUrl: model.imageUrl,
            isPrimary: isPrimary || parsedImages.isEmpty,
            displayOrder: model.displayOrder,
          ));
        }
      } else if (candidate is String) {
        final trimmed = candidate.trim();
        if (trimmed.isEmpty) return;
        // Check if string is a JSON-encoded array or map
        if ((trimmed.startsWith('[') && trimmed.endsWith(']')) ||
            (trimmed.startsWith('{') && trimmed.endsWith('}'))) {
          try {
            final decoded = jsonDecode(trimmed);
            if (decoded is List) {
              for (final sub in decoded) {
                handleImageCandidate(sub, isPrimary: isPrimary);
              }
              return;
            } else if (decoded is Map) {
              handleImageCandidate(decoded, isPrimary: isPrimary);
              return;
            }
          } catch (_) {}
        }
        // Check for comma-separated URLs
        if (trimmed.contains(',') && !trimmed.startsWith('data:')) {
          for (final part in trimmed.split(',')) {
            final pTrim = part.trim();
            if (pTrim.isNotEmpty) addUrlIfValid(pTrim, isPrimary: isPrimary);
          }
          return;
        }
        addUrlIfValid(trimmed, isPrimary: isPrimary);
      } else if (candidate is List) {
        for (final item in candidate) {
          handleImageCandidate(item, isPrimary: isPrimary);
        }
      }
    }

    // 1. Primary image keys
    for (final pk in [
      'primary_image',
      'primary_image_url',
      'featured_image',
      'featured_image_url',
      'main_image',
      'main_image_url',
      'cover_image',
      'cover',
      'thumbnail',
      'thumbnail_url',
    ]) {
      handleImageCandidate(json[pk], isPrimary: true);
    }

    // 2. Images lists / arrays / collections
    for (final lk in [
      'images',
      'product_images',
      'photos',
      'pictures',
      'gallery',
      'media',
      'attachments',
      'files',
      'assets',
      'image_urls',
      'photo_urls',
      'items',
    ]) {
      handleImageCandidate(json[lk]);
    }

    // 3. Direct scalar keys on product JSON
    for (final dk in [
      'image_url',
      'image',
      'photo_url',
      'photo',
      'picture_url',
      'picture',
      'file_url',
      'file_path',
      'file_id',
      'file',
      'banner_image',
      'banner_url',
      'banner',
      'media_url',
      'src',
      'source',
      'avatar',
      'icon',
      'url',
    ]) {
      handleImageCandidate(json[dk]);
    }

    // 4. Nested metadata or attributes
    for (final metaKey in ['attributes', 'meta', 'metadata', 'details', 'extra']) {
      final metaVal = json[metaKey];
      if (metaVal is Map) {
        final metaMap = Map<String, dynamic>.from(metaVal);
        for (final k in ['image', 'images', 'photo', 'photos', 'picture', 'pictures', 'thumbnail', 'file', 'primary_image']) {
          handleImageCandidate(metaMap[k]);
        }
      }
    }

    // 5. Variants
    final rawVariants = json['variants'];
    List<ProductVariantModel> parsedVariants = [];
    if (rawVariants is List) {
      parsedVariants = rawVariants
          .whereType<Map>()
          .map((m) => ProductVariantModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();

      // Check variant images
      for (final v in rawVariants) {
        if (v is Map) {
          final vMap = Map<String, dynamic>.from(v);
          for (final vk in [
            'image',
            'image_url',
            'images',
            'photos',
            'pictures',
            'file',
            'file_url',
            'thumbnail',
            'photo',
            'picture',
          ]) {
            handleImageCandidate(vMap[vk]);
          }
          if (vMap['attributes'] is Map) {
            final attr = Map<String, dynamic>.from(vMap['attributes'] as Map);
            for (final ak in ['image', 'image_url', 'images', 'photo', 'picture', 'file']) {
              handleImageCandidate(attr[ak]);
            }
          }
        }
      }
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
