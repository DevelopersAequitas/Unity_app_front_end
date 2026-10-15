import '../entities/store_product_entity.dart';

abstract class StoreWishlistRepository {
  Future<List<StoreProductEntity>> getWishlist();
  Future<bool> isWishlisted(String productId);
  Future<void> addToWishlist(StoreProductEntity product);
  Future<void> removeFromWishlist(String productId);
  Future<bool> toggleWishlist(StoreProductEntity product);
  Future<void> moveToCart(String productId);
  Future<void> clearWishlist();
}
