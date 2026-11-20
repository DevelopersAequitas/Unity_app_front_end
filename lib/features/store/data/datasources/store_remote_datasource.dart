import 'package:dio/dio.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/constants/store_api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/store_address_model.dart';
import '../models/store_banner_model.dart';
import '../models/store_cart_model.dart';
import '../models/store_category_model.dart';
import '../models/store_config_model.dart';
import '../models/store_membership_model.dart';
import '../models/store_order_model.dart';
import '../models/store_pickup_point_model.dart';
import '../models/store_policy_model.dart';
import '../models/store_product_model.dart';
import '../models/store_quote_model.dart';
import '../models/store_tracking_model.dart';
import '../models/store_wallet_model.dart';

abstract class StoreRemoteDataSource {
  Future<StoreConfigModel> getStoreConfig();
  Future<List<StoreBannerModel>> getStoreBanners({
    int page = 1,
    int perPage = 10,
  });
  Future<StoreWalletModel> getWalletBalance();
  Future<List<StoreCategoryModel>> getCategories();
  Future<List<StoreProductModel>> getProducts({
    String? categoryId,
    String? type,
    int? minCoins,
    int? maxCoins,
    String? sort,
    String? query,
    int page = 1,
    int perPage = 20,
  });
  Future<List<StoreProductModel>> getFeaturedProducts();
  Future<StoreProductModel> getProductDetail(String id);

  // Cart operations
  Future<StoreCartModel> getCart();
  Future<StoreCartModel> addToCart({
    required String productId,
    String? variantId,
    int quantity = 1,
  });
  Future<StoreCartModel> updateCartItemQuantity(
    String cartItemId,
    int quantity,
  );
  Future<StoreCartModel> removeCartItem(String cartItemId);
  Future<bool> validateCart();

  // Address & Pickup
  Future<List<StoreAddressModel>> getAddresses();
  Future<StoreAddressModel> createAddress(StoreAddressModel address);
  Future<List<StorePickupPointModel>> getPickupPoints(String? pincode);

  // Quote & OTP
  Future<StoreQuoteModel> createCheckoutQuote({
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
  });
  Future<Map<String, dynamic>> sendCheckoutOtp(String quoteId);
  Future<String> verifyCheckoutOtp(String challengeId, String otp);

  // Orders & Tracking
  Future<StoreOrderModel> placeOrder({
    required String quoteId,
    required String quoteToken,
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
    String? verificationToken,
  });
  Future<List<StoreOrderModel>> getOrders({
    int page = 1,
    int perPage = 20,
    String? status,
  });
  Future<StoreOrderModel> getOrderDetail(String id);
  Future<bool> cancelOrder(String id, String reason);
  Future<bool> submitReturn(
    String id,
    String reason, {
    String? description,
    List<String>? photos,
    String? orderItemId,
  });
  Future<StoreTrackingModel> getOrderTracking(String id);

  // Membership with Coins (#40 - #43)
  Future<StoreMembershipStatusModel> getMembershipStatus();
  Future<List<StoreMembershipPlanModel>> getMembershipPlans();
  Future<StoreMembershipQuoteModel> getMembershipQuote(String planId);
  Future<StoreMembershipRenewResultModel> renewMembershipWithCoins(
    String planId, [
    int? coins,
  ]);

  // Store Policies (#63 - #64)
  Future<List<StorePolicyModel>> getStorePolicies();
  Future<StorePolicyModel> getStorePolicy(String key);
}

class StoreRemoteDataSourceImpl implements StoreRemoteDataSource {
  final DioClient dioClient;

  const StoreRemoteDataSourceImpl({required this.dioClient});

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  String _extractErrorMessage(DioException e, String fallback) {
    if (e.response?.data is Map) {
      final data = e.response!.data as Map;
      if (data['errors'] is Map) {
        final errs = data['errors'] as Map;
        final first = errs.values.firstOrNull;
        if (first is List && first.isNotEmpty) {
          return first.first.toString();
        } else if (first != null) {
          return first.toString();
        }
      }
      final msg = data['message']?.toString();
      if (msg != null &&
          msg.trim().isNotEmpty &&
          msg != 'The given data was invalid.') {
        return msg.trim();
      }
    }
    return fallback;
  }

  @override
  Future<StoreConfigModel> getStoreConfig() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.storeConfig);
      final data = _asMap(res.data['data']);
      return StoreConfigModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load store configuration',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<StoreBannerModel>> getStoreBanners({
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final res = await dioClient.dio.get(
        StoreApiEndpoints.storeBanners,
        queryParameters: {'page': page, 'per_page': perPage},
      );
      final data = res.data['data'];
      List items = [];
      if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      } else if (data is List) {
        items = data;
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((m) => StoreBannerModel.fromJson(m))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<StoreWalletModel> getWalletBalance() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.wallet);
      final data = _asMap(res.data['data']);
      try {
        final statusRes = await dioClient.dio.get(
          StoreApiEndpoints.walletStatus,
        );
        if (statusRes.data['data'] is Map) {
          data.addAll(Map<String, dynamic>.from(statusRes.data['data'] as Map));
        }
      } catch (_) {}
      return StoreWalletModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to retrieve wallet balance',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<StoreCategoryModel>> getCategories() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.storeCategories);
      final data = res.data['data'];
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((m) => StoreCategoryModel.fromJson(m))
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load merchandise categories',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<StoreProductModel>> getProducts({
    String? categoryId,
    String? type,
    int? minCoins,
    int? maxCoins,
    String? sort,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': perPage};
      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams['category_id'] = categoryId;
      }
      if (type != null && type.isNotEmpty) {
        queryParams['type'] = type;
      }
      if (minCoins != null) queryParams['min_coins'] = minCoins;
      if (maxCoins != null) queryParams['max_coins'] = maxCoins;
      if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;
      if (query != null && query.trim().isNotEmpty) {
        queryParams['q'] = query.trim();
        queryParams['search'] = query.trim();
      }

      final endpoint = (query != null && query.trim().isNotEmpty)
          ? StoreApiEndpoints.searchProducts
          : StoreApiEndpoints.storeProducts;

      final res = await dioClient.dio.get(
        endpoint,
        queryParameters: queryParams,
      );
      final data = res.data['data'];
      List items = [];
      if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      } else if (data is List) {
        items = data;
      }
      return items
          .where((e) => e is Map)
          .map(
            (m) =>
                StoreProductModel.fromJson(Map<String, dynamic>.from(m as Map)),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load products catalog',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<StoreProductModel>> getFeaturedProducts() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.featuredProducts);
      final data = res.data['data'];
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      }
      return items
          .where((e) => e is Map)
          .map(
            (m) =>
                StoreProductModel.fromJson(Map<String, dynamic>.from(m as Map)),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load featured products',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreProductModel> getProductDetail(String id) async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.productDetail(id));
      final data = _asMap(res.data['data']);
      return StoreProductModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load product details',
        statusCode: e.response?.statusCode,
      );
    }
  }

  // ===================== CART =====================

  @override
  Future<StoreCartModel> getCart() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.cart);
      final data = _asMap(res.data['data']);
      return StoreCartModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to retrieve shopping cart',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreCartModel> addToCart({
    required String productId,
    String? variantId,
    int quantity = 1,
  }) async {
    try {
      final body = <String, dynamic>{
        'product_id': productId,
        'quantity': quantity,
      };
      if (variantId != null && variantId.isNotEmpty && variantId != productId) {
        body['product_variant_id'] = variantId;
        body['variant_id'] = variantId;
      }
      final res = await dioClient.dio.post(
        StoreApiEndpoints.cartItems,
        data: body,
      );
      final data = res.data['data'];
      if (data is Map<String, dynamic> && data.containsKey('items')) {
        return StoreCartModel.fromJson(data);
      }
      return await getCart();
    } on DioException catch (e) {
      throw ApiException(
        message: _extractErrorMessage(e, 'Failed to add item to cart'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreCartModel> updateCartItemQuantity(
    String cartItemId,
    int quantity,
  ) async {
    try {
      final res = await dioClient.dio.patch(
        StoreApiEndpoints.cartItem(cartItemId),
        data: {'quantity': quantity},
      );
      final data = res.data['data'];
      if (data is Map<String, dynamic> && data.containsKey('items')) {
        return StoreCartModel.fromJson(data);
      }
      return await getCart();
    } on DioException catch (e) {
      throw ApiException(
        message: _extractErrorMessage(e, 'Failed to update cart quantity'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreCartModel> removeCartItem(String cartItemId) async {
    try {
      final res = await dioClient.dio.delete(
        StoreApiEndpoints.cartItem(cartItemId),
      );
      final data = res.data['data'];
      if (data is Map<String, dynamic> && data.containsKey('items')) {
        return StoreCartModel.fromJson(data);
      }
      return await getCart();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to remove item from cart',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> validateCart() async {
    try {
      final res = await dioClient.dio.post(StoreApiEndpoints.cartValidate);
      return res.data['success'] == true;
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Cart validation failed',
        statusCode: e.response?.statusCode,
      );
    }
  }

  // ===================== ADDRESS & PICKUP =====================

  @override
  Future<List<StoreAddressModel>> getAddresses() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.addresses);
      final data = res.data['data'];
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((m) => StoreAddressModel.fromJson(m))
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load saved addresses',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreAddressModel> createAddress(StoreAddressModel address) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.addresses,
        data: address.toJson(),
      );
      final data = _asMap(res.data['data']);
      return StoreAddressModel.fromJson(data);
    } on DioException catch (e) {
      String msg = 'Failed to create delivery address';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        if (data['errors'] is Map) {
          final errs = data['errors'] as Map;
          final first = errs.values.firstOrNull;
          if (first is List && first.isNotEmpty) {
            msg = first.first.toString();
          } else if (first != null) {
            msg = first.toString();
          }
        } else if (data['message'] != null) {
          msg = data['message'].toString();
        }
      }
      throw ApiException(message: msg, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<List<StorePickupPointModel>> getPickupPoints(String? pincode) async {
    try {
      final queryParams = pincode != null ? {'pincode': pincode} : null;
      final res = await dioClient.dio.get(
        StoreApiEndpoints.pickupPoints,
        queryParameters: queryParams,
      );
      final data = res.data['data'];
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((m) => StorePickupPointModel.fromJson(m))
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load pickup points',
        statusCode: e.response?.statusCode,
      );
    }
  }

  // ===================== QUOTE & OTP =====================

  @override
  Future<StoreQuoteModel> createCheckoutQuote({
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
  }) async {
    try {
      final body = <String, dynamic>{
        'delivery_mode': deliveryType,
        'delivery_type': deliveryType,
        if (addressId != null) ...{
          'shipping_address_id': addressId,
          'address_id': addressId,
        },
        if (pickupPointId != null) ...{'pickup_point_id': pickupPointId},
      };
      final res = await dioClient.dio.post(
        StoreApiEndpoints.checkoutQuote,
        data: body,
      );
      final raw = res.data is Map ? (res.data['data'] ?? res.data) : res.data;
      final rawMap = _asMap(raw);
      final data = rawMap['quote'] is Map ? _asMap(rawMap['quote']) : rawMap;
      return StoreQuoteModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message: _extractErrorMessage(
          e,
          'Failed to generate checkout valuation quote',
        ),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> sendCheckoutOtp(String quoteId) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.checkoutOtpSend,
        data: {'quote_id': quoteId},
      );
      return _asMap(res.data['data']);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to send OTP challenge',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<String> verifyCheckoutOtp(String challengeId, String otp) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.checkoutOtpVerify,
        data: {'challenge_id': challengeId, 'otp': otp},
      );
      final data = _asMap(res.data['data']);
      return data['verification_token']?.toString() ?? '';
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Invalid or expired OTP',
        statusCode: e.response?.statusCode,
      );
    }
  }

  // ===================== ORDERS & TRACKING =====================

  @override
  Future<StoreOrderModel> placeOrder({
    required String quoteId,
    required String quoteToken,
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
    String? verificationToken,
  }) async {
    try {
      final body = <String, dynamic>{
        'quote_id': quoteId,
        'quote_token': quoteToken,
        'delivery_mode': deliveryType,
        'delivery_type': deliveryType,
        if (addressId != null) ...{
          'shipping_address_id': addressId,
          'address_id': addressId,
        },
        if (pickupPointId != null) ...{'pickup_point_id': pickupPointId},
        if (verificationToken != null) ...{
          'verification_token': verificationToken,
        },
      };
      final res = await dioClient.dio.post(
        StoreApiEndpoints.orders,
        data: body,
      );
      final raw = res.data is Map ? (res.data['data'] ?? res.data) : res.data;
      final rawMap = _asMap(raw);
      final data = rawMap['order'] is Map ? _asMap(rawMap['order']) : rawMap;
      return StoreOrderModel.fromJson(data);
    } on DioException catch (e) {
      String msg = 'Order placement failed. Your coins remain safe.';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        if (data['errors'] is Map) {
          final errs = data['errors'] as Map;
          final first = errs.values.firstOrNull;
          if (first is List && first.isNotEmpty) {
            msg = first.first.toString();
          } else if (first != null) {
            msg = first.toString();
          }
        } else if (data['message'] != null) {
          msg = data['message'].toString();
        }
      }
      throw ApiException(message: msg, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<List<StoreOrderModel>> getOrders({
    int page = 1,
    int perPage = 20,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
        if (status != null && status.isNotEmpty) 'status': status,
      };
      final res = await dioClient.dio.get(
        StoreApiEndpoints.orders,
        queryParameters: queryParams,
      );
      final data = res.data['data'];
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      }

      return items
          .whereType<Map<String, dynamic>>()
          .map((m) => StoreOrderModel.fromJson(m))
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load order history',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreOrderModel> getOrderDetail(String id) async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.orderDetail(id));
      final raw = res.data is Map ? (res.data['data'] ?? res.data) : res.data;
      final rawMap = _asMap(raw);
      final data = rawMap['order'] is Map ? _asMap(rawMap['order']) : rawMap;

      return StoreOrderModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load order details',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> cancelOrder(String id, String reason) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.cancelOrder(id),
        data: {'reason': reason},
      );
      return res.data['success'] == true;
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to cancel order',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> submitReturn(
    String id,
    String reason, {
    String? description,
    List<String>? photos,
    String? orderItemId,
  }) async {
    try {
      final payload = <String, dynamic>{
        'reason': reason,
        'reason_code': reason,
        if (orderItemId != null && orderItemId.isNotEmpty) ...{
          'order_item_id': orderItemId,
          'item_id': orderItemId,
        },
        if (description != null && description.isNotEmpty) ...{
          'description': description,
          'reason_description': description,
        },
        if (photos != null && photos.isNotEmpty) ...{
          'photos': photos,
          'proof_images': photos,
        },
      };
      final res = await dioClient.dio.post(
        StoreApiEndpoints.submitReturn(id),
        data: payload,
      );
      if ((res.data is Map && res.data['success'] == true) ||
          res.statusCode == 200 ||
          res.statusCode == 201) {
        try {
          final store = dioClient.cacheStore;
          if (store != null) {
            final raw =
                await store.get<Map>(
                  AppCacheBoxes.appCacheBox,
                  'user_order_returns',
                ) ??
                {};
            final map = Map<String, dynamic>.from(raw);
            map[id] = 'REQUESTED';
            await store.set(
              AppCacheBoxes.appCacheBox,
              'user_order_returns',
              map,
            );
          }
        } catch (_) {}
        return true;
      }
      return false;
    } on DioException catch (e) {
      final raw =
          e.response?.data?['message']?.toString() ??
          e.response?.data?['error']?.toString() ??
          'Failed to submit return request';
      final clean =
          (raw.trim().isNotEmpty &&
              !raw.startsWith('{') &&
              !raw.startsWith('['))
          ? raw.trim()
          : 'Failed to submit return request';
      throw ApiException(message: clean, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<StoreTrackingModel> getOrderTracking(String id) async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.orderTracking(id));
      final data = _asMap(res.data['data']);
      return StoreTrackingModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load order tracking details',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreMembershipStatusModel> getMembershipStatus() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.membershipStatus);
      final data = _asMap(res.data['data'] ?? res.data);
      return StoreMembershipStatusModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load membership status',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<StoreMembershipPlanModel>> getMembershipPlans() async {
    try {
      final res = await dioClient.dio.get(StoreApiEndpoints.membershipPlans);
      final rawData = res.data['data'] ?? res.data;
      List list = [];
      if (rawData is List) {
        list = rawData;
      } else if (rawData is Map) {
        if (rawData['plans'] is List) {
          list = rawData['plans'] as List;
        } else if (rawData['data'] is List) {
          list = rawData['data'] as List;
        } else if (rawData['items'] is List) {
          list = rawData['items'] as List;
        }
      }
      return list
          .whereType<Map<String, dynamic>>()
          .map((m) => StoreMembershipPlanModel.fromJson(m))
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load membership plans',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreMembershipQuoteModel> getMembershipQuote(String planId) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.membershipQuote,
        data: {'plan_id': planId, 'product_id': planId},
      );
      final data = _asMap(res.data['data'] ?? res.data);
      return StoreMembershipQuoteModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to calculate membership quote',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StoreMembershipRenewResultModel> renewMembershipWithCoins(
    String planId, [
    int? coins,
  ]) async {
    try {
      final res = await dioClient.dio.post(
        StoreApiEndpoints.membershipRenew,
        data: {
          'plan_id': planId,
          'product_id': planId,
          if (coins != null && coins > 0) ...{
            'coins': coins,
            'price_coins': coins,
            'coins_paid': coins,
          },
        },
      );
      final data = _asMap(res.data['data'] ?? res.data);
      return StoreMembershipRenewResultModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to renew membership with coins',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<StorePolicyModel>> getStorePolicies() async {
    try {
      final res = await dioClient.dio.get(
        StoreApiEndpoints.storePolicies,
        queryParameters: {'per_page': 50, 'all': 1},
      );
      final data = res.data['data'];
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] is List) {
        items = data['data'] as List;
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((m) => StorePolicyModel.fromJson(m))
          .toList();
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ??
            'Failed to load store policies',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<StorePolicyModel> getStorePolicy(String key) async {
    try {
      final res = await dioClient.dio.get(
        StoreApiEndpoints.storePolicyDetail(key),
      );
      final data = _asMap(res.data['data'] ?? res.data);
      return StorePolicyModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        message:
            e.response?.data?['message']?.toString() ?? 'Failed to load policy',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
