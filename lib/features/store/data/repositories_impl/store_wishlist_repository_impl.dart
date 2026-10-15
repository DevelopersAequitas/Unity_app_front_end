import '../../domain/entities/store_product_entity.dart';
import '../../domain/repositories/store_wishlist_repository.dart';
import '../datasources/store_wishlist_local_datasource.dart';
import '../datasources/store_wishlist_remote_datasource.dart';

class StoreWishlistRepositoryImpl implements StoreWishlistRepository {
  final StoreWishlistRemoteDataSource remoteDataSource;
  final StoreWishlistLocalDataSource? localDataSource;

  StoreWishlistRepositoryImpl({
    required this.remoteDataSource,
    this.localDataSource,
  });

  @override
  Future<List<StoreProductEntity>> getWishlist() async {
    try {
      final items = await remoteDataSource.getWishlist();
      if (localDataSource != null) {
        await localDataSource!.clearWishlist();
        for (final item in items.reversed) {
          await localDataSource!.addToWishlist(item);
        }
      }
      return items;
    } catch (_) {
      if (localDataSource != null) {
        final cached = await localDataSource!.getWishlist();
        if (cached.isNotEmpty) return cached;
      }
      rethrow;
    }
  }

  @override
  Future<bool> isWishlisted(String productId) async {
    try {
      return await remoteDataSource.checkWishlistStatus(productId);
    } catch (_) {
      if (localDataSource != null) {
        return await localDataSource!.isWishlisted(productId);
      }
      return false;
    }
  }

  @override
  Future<void> addToWishlist(StoreProductEntity product) async {
    await remoteDataSource.toggleWishlist(productId: product.id);
    if (localDataSource != null) {
      await localDataSource!.addToWishlist(product);
    }
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    await remoteDataSource.removeFromWishlist(productId);
    if (localDataSource != null) {
      await localDataSource!.removeFromWishlist(productId);
    }
  }

  @override
  Future<bool> toggleWishlist(StoreProductEntity product) async {
    final inWishlist = await remoteDataSource.toggleWishlist(productId: product.id);
    if (localDataSource != null) {
      if (inWishlist) {
        await localDataSource!.addToWishlist(product);
      } else {
        await localDataSource!.removeFromWishlist(product.id);
      }
    }
    return inWishlist;
  }

  @override
  Future<void> moveToCart(String productId) async {
    await remoteDataSource.moveToCart(productId);
    if (localDataSource != null) {
      await localDataSource!.removeFromWishlist(productId);
    }
  }

  @override
  Future<void> clearWishlist() async {
    if (localDataSource != null) {
      await localDataSource!.clearWishlist();
    }
  }
}
