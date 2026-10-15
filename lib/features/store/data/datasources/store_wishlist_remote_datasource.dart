import 'package:dio/dio.dart';
import '../../../../core/constants/store_api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/store_product_entity.dart';
import '../models/store_product_model.dart';

abstract class StoreWishlistRemoteDataSource {
  Future<List<StoreProductEntity>> getWishlist();
  Future<bool> toggleWishlist({required String productId, String? variantId});
  Future<void> removeFromWishlist(String productId);
  Future<bool> moveToCart(String productId);
  Future<bool> checkWishlistStatus(String productId);
}

class StoreWishlistRemoteDataSourceImpl implements StoreWishlistRemoteDataSource {
  final DioClient dioClient;
  final Map<String, String> _productToWishlistId = {};

  StoreWishlistRemoteDataSourceImpl
  ({required this.dioClient});

  @override
  Future<List<StoreProductEntity>> getWishlist() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.storeWishlist);
      final dynamic rawData = res.data['data'];
      final List<dynamic> itemsList;

      if (rawData is Map && rawData['items'] is List) {
        itemsList = rawData['items'] as List<dynamic>;
      } else if (rawData is List) {
        itemsList = rawData;
      } else {
        itemsList = [];
      }

      final List<StoreProductEntity> results = [];
      for (final item in itemsList) {
        if (item is Map) {
          final itemMap = Map<String, dynamic>.from(item);
          final wishlistId = itemMap['id']?.toString() ?? '';
          final prodMap = itemMap['product'] is Map
              ? Map<String, dynamic>.from(itemMap['product'] as Map)
              : itemMap;

          final prodId = prodMap['id']?.toString() ?? itemMap['product_id']?.toString() ?? '';
          if (prodId.isNotEmpty) {
            prodMap['id'] = prodId;
            if (wishlistId.isNotEmpty) {
              _productToWishlistId[prodId] = wishlistId;
            }
          }

          final model = StoreProductModel.fromJson(prodMap);
          results.add(model.toEntity());
        }
      }
      return results;
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Failed to load wishlist',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> toggleWishlist({required String productId, String? variantId}) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.storeWishlistToggle,
        data: {
          'product_id': productId,
          'variant_id': variantId,
        },
      );
      final dynamic data = res.data['data'];
      if (data is Map) {
        final wishlistId = data['wishlist_id']?.toString();
        if (wishlistId != null && wishlistId.isNotEmpty) {
          _productToWishlistId[productId] = wishlistId;
        }
        return data['in_wishlist'] == true;
      }
      return true;
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Failed to toggle wishlist item',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    try {
      await dioClient.dio.delete(
        StoreApiEndpoints.storeWishlistRemoveByProduct(productId),
      );
      _productToWishlistId.remove(productId);
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Failed to remove from wishlist',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> moveToCart(String productId) async {
    try {
      final wishlistId = _productToWishlistId[productId];
      if (wishlistId != null && wishlistId.isNotEmpty) {
        await dioClient.dio.post(
          StoreApiEndpoints.storeWishlistMoveToCart(wishlistId),
        );
        _productToWishlistId.remove(productId);
        return true;
      } else {
        // Fallback: remove from wishlist if wishlistId not mapped
        await removeFromWishlist(productId);
        return true;
      }
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Failed to move item to cart',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> checkWishlistStatus(String productId) async {
    try {
      final res = await dioClient.dio.get(
        StoreApiEndpoints.storeWishlistCheck(productId),
      );
      final dynamic data = res.data['data'];
      if (data is Map) {
        return data['in_wishlist'] == true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
