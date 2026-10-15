import '../../../../core/cache/cache_store.dart';
import '../../domain/entities/store_product_entity.dart';
import '../models/store_product_model.dart';

abstract class StoreWishlistLocalDataSource {
  Future<List<StoreProductEntity>> getWishlist();
  Future<bool> isWishlisted(String productId);
  Future<void> addToWishlist(StoreProductEntity product);
  Future<void> removeFromWishlist(String productId);
  Future<bool> toggleWishlist(StoreProductEntity product);
  Future<void> clearWishlist();
}

class StoreWishlistLocalDataSourceImpl implements StoreWishlistLocalDataSource {
  static const String _boxName = 'peers_store_wishlist_box';
  static const String _cacheKey = 'user_wishlist_products';

  final CacheStore cacheStore;

  StoreWishlistLocalDataSourceImpl({required this.cacheStore});

  @override
  Future<List<StoreProductEntity>> getWishlist() async {
    try {
      final raw = await cacheStore.get<dynamic>(_boxName, _cacheKey);
      if (raw == null) return [];

      final List<dynamic> list;
      if (raw is List) {
        list = raw;
      } else {
        return [];
      }

      final results = <StoreProductEntity>[];
      for (final item in list) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          results.add(StoreProductModel.fromJson(map).toEntity());
        }
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> isWishlisted(String productId) async {
    final list = await getWishlist();
    return list.any((p) => p.id == productId);
  }

  @override
  Future<void> addToWishlist(StoreProductEntity product) async {
    final list = await getWishlist();
    if (!list.any((p) => p.id == product.id)) {
      list.insert(0, product);
      await _save(list);
    }
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    final list = await getWishlist();
    final updated = list.where((p) => p.id != productId).toList();
    await _save(updated);
  }

  @override
  Future<bool> toggleWishlist(StoreProductEntity product) async {
    final list = await getWishlist();
    final exists = list.any((p) => p.id == product.id);
    if (exists) {
      final updated = list.where((p) => p.id != product.id).toList();
      await _save(updated);
      return false; // Removed
    } else {
      list.insert(0, product);
      await _save(list);
      return true; // Added
    }
  }

  @override
  Future<void> clearWishlist() async {
    await cacheStore.delete(_boxName, _cacheKey);
  }

  Future<void> _save(List<StoreProductEntity> items) async {
    final mapped = items.map(_productToMap).toList();
    await cacheStore.set(_boxName, _cacheKey, mapped);
  }

  Map<String, dynamic> _productToMap(StoreProductEntity p) => {
        'id': p.id,
        'name': p.name,
        'slug': p.slug,
        'sku': p.sku,
        'type': p.type,
        'category_id': p.categoryId,
        'category': {'id': p.categoryId, 'name': p.categoryName},
        'coin_price': p.coinPrice,
        'mrp': p.mrp,
        'short_description': p.shortDescription,
        'description': p.description,
        'is_featured': p.isFeatured,
        'is_active': p.isActive,
        'stock_qty': p.stockQty,
        'delivery_modes': p.deliveryModes,
        'return_allowed': p.returnAllowed,
        'return_window_days': p.returnWindowDays,
        'images': p.images
            .map((i) => {
                  'id': i.id,
                  'image_url': i.imageUrl,
                  'is_primary': i.isPrimary,
                  'display_order': i.displayOrder,
                })
            .toList(),
        'variants': p.variants
            .map((v) => {
                  'id': v.id,
                  'product_id': v.productId,
                  'name': v.name,
                  'sku': v.sku,
                  'coin_price': v.coinPrice,
                  'mrp': v.mrp,
                  'stock_qty': v.stockQty,
                  'reserved_qty': v.reservedQty,
                  'is_active': v.isActive,
                  'attributes': v.attributes,
                })
            .toList(),
        'average_rating': p.averageRating,
        'total_reviews': p.totalReviews,
      };
}
