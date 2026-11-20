import 'package:unity_app/features/store/data/models/store_config_model.dart';

import '../../domain/entities/store_address_entity.dart';
import '../../domain/entities/store_banner_entity.dart';
import '../../domain/entities/store_cart_entity.dart';
import '../../domain/entities/store_category_entity.dart';
import '../../domain/entities/store_config_entity.dart';
import '../../domain/entities/store_home_data_entity.dart';
import '../../domain/entities/store_membership_entity.dart';
import '../../domain/entities/store_order_entity.dart';
import '../../domain/entities/store_pickup_point_entity.dart';
import '../../domain/entities/store_policy_entity.dart';
import '../../domain/entities/store_product_entity.dart';
import '../../domain/entities/store_quote_entity.dart';
import '../../domain/entities/store_tracking_entity.dart';
import '../../domain/entities/store_wallet_entity.dart';
import '../../domain/repositories/store_repository.dart';
import '../datasources/store_remote_datasource.dart';
import '../models/store_address_model.dart';

class StoreRepositoryImpl implements StoreRepository {
  final StoreRemoteDataSource remoteDataSource;

  const StoreRepositoryImpl({required this.remoteDataSource});

  @override
  Future<StoreConfigEntity> getStoreConfig() async {
    final model = await remoteDataSource.getStoreConfig();
    return model.toEntity();
  }

  @override
  Future<List<StoreBannerEntity>> getStoreBanners({
    int page = 1,
    int perPage = 10,
  }) async {
    final models = await remoteDataSource.getStoreBanners(
      page: page,
      perPage: perPage,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StoreWalletEntity> getWalletBalance() async {
    final model = await remoteDataSource.getWalletBalance();
    return model.toEntity();
  }

  @override
  Future<List<StoreCategoryEntity>> getCategories() async {
    final models = await remoteDataSource.getCategories();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<StoreProductEntity>> getProducts({
    String? categoryId,
    String? type,
    int? minCoins,
    int? maxCoins,
    String? sort,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    final models = await remoteDataSource.getProducts(
      categoryId: categoryId,
      type: type,
      minCoins: minCoins,
      maxCoins: maxCoins,
      sort: sort,
      query: query,
      page: page,
      perPage: perPage,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<StoreProductEntity>> getFeaturedProducts() async {
    final models = await remoteDataSource.getFeaturedProducts();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StoreProductEntity> getProductDetail(String id) async {
    final model = await remoteDataSource.getProductDetail(id);
    return model.toEntity();
  }

  @override
  Future<StoreHomeDataEntity> getStoreHomeData() async {
    StoreConfigModel configModel;
    try {
      configModel = await remoteDataSource.getStoreConfig();
    } catch (_) {
      configModel = StoreConfigModel.fromJson({});
    }

    List<StoreBannerEntity> banners = [];
    try {
      final bannerModels = await remoteDataSource.getStoreBanners();
      banners = bannerModels.map((b) => b.toEntity()).toList();
    } catch (_) {
      banners = [];
    }
    if (banners.isEmpty && configModel.banners.isNotEmpty) {
      banners = configModel.banners.map((b) => b.toEntity()).toList();
    }

    List<StoreCategoryEntity> categories = [];
    try {
      final catModels = await remoteDataSource.getCategories();
      categories = catModels.map((c) => c.toEntity()).toList();
    } catch (_) {
      categories = [];
    }

    List<StoreProductEntity> featured = [];
    try {
      final featModels = await remoteDataSource.getFeaturedProducts();
      featured = featModels.map((f) => f.toEntity()).toList();
    } catch (_) {
      featured = [];
    }

    List<StoreProductEntity> allProducts = [];
    try {
      final productModels = await remoteDataSource.getProducts(perPage: 20);
      allProducts = productModels.map((p) => p.toEntity()).toList();
    } catch (_) {
      allProducts = [];
    }

    // Fallback: If no featured products marked on backend, use top catalog products
    if (featured.isEmpty && allProducts.isNotEmpty) {
      featured = allProducts.take(6).toList();
    }

    StoreWalletEntity? walletEntity;
    try {
      final walletModel = await remoteDataSource.getWalletBalance();
      walletEntity = walletModel.toEntity();
    } catch (_) {
      walletEntity = null;
    }

    return StoreHomeDataEntity(
      config: configModel.toEntity(),
      banners: banners,
      categories: categories,
      featuredProducts: featured,
      allProducts: allProducts,
      wallet: walletEntity,
    );
  }

  // ===================== CART =====================

  @override
  Future<StoreCartEntity> getCart() async {
    final model = await remoteDataSource.getCart();
    return model.toEntity();
  }

  @override
  Future<StoreCartEntity> addToCart({
    required String productId,
    String? variantId,
    int quantity = 1,
  }) async {
    final model = await remoteDataSource.addToCart(
      productId: productId,
      variantId: variantId,
      quantity: quantity,
    );
    return model.toEntity();
  }

  @override
  Future<StoreCartEntity> updateCartItemQuantity(
    String cartItemId,
    int quantity,
  ) async {
    final model = await remoteDataSource.updateCartItemQuantity(
      cartItemId,
      quantity,
    );
    return model.toEntity();
  }

  @override
  Future<StoreCartEntity> removeCartItem(String cartItemId) async {
    final model = await remoteDataSource.removeCartItem(cartItemId);
    return model.toEntity();
  }

  @override
  Future<bool> validateCart() async {
    return remoteDataSource.validateCart();
  }

  // ===================== ADDRESS & PICKUP =====================

  @override
  Future<List<StoreAddressEntity>> getAddresses() async {
    final models = await remoteDataSource.getAddresses();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StoreAddressEntity> createAddress(StoreAddressEntity address) async {
    final model = StoreAddressModel(
      id: address.id,
      fullName: address.fullName,
      phone: address.phone,
      addressLine1: address.addressLine1,
      addressLine2: address.addressLine2,
      city: address.city,
      state: address.state,
      pincode: address.pincode,
      isDefault: address.isDefault,
    );
    final result = await remoteDataSource.createAddress(model);
    return result.toEntity();
  }

  @override
  Future<List<StorePickupPointEntity>> getPickupPoints(String? pincode) async {
    final models = await remoteDataSource.getPickupPoints(pincode);
    return models.map((m) => m.toEntity()).toList();
  }

  // ===================== QUOTE & OTP =====================

  @override
  Future<StoreQuoteEntity> createCheckoutQuote({
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
  }) async {
    final model = await remoteDataSource.createCheckoutQuote(
      deliveryType: deliveryType,
      addressId: addressId,
      pickupPointId: pickupPointId,
    );
    return model.toEntity();
  }

  @override
  Future<Map<String, dynamic>> sendCheckoutOtp(String quoteId) async {
    return remoteDataSource.sendCheckoutOtp(quoteId);
  }

  @override
  Future<String> verifyCheckoutOtp(String challengeId, String otp) async {
    return remoteDataSource.verifyCheckoutOtp(challengeId, otp);
  }

  // ===================== ORDERS & TRACKING =====================

  @override
  Future<StoreOrderEntity> placeOrder({
    required String quoteId,
    required String quoteToken,
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
    String? verificationToken,
  }) async {
    final model = await remoteDataSource.placeOrder(
      quoteId: quoteId,
      quoteToken: quoteToken,
      deliveryType: deliveryType,
      addressId: addressId,
      pickupPointId: pickupPointId,
      verificationToken: verificationToken,
    );
    return model.toEntity();
  }

  @override
  Future<List<StoreOrderEntity>> getOrders({
    int page = 1,
    int perPage = 20,
    String? status,
  }) async {
    final models = await remoteDataSource.getOrders(
      page: page,
      perPage: perPage,
      status: status,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StoreOrderEntity> getOrderDetail(String id) async {
    final model = await remoteDataSource.getOrderDetail(id);
    return model.toEntity();
  }

  @override
  Future<bool> cancelOrder(String id, String reason) async {
    return remoteDataSource.cancelOrder(id, reason);
  }

  @override
  Future<bool> submitReturn(
    String id,
    String reason, {
    String? description,
    List<String>? photos,
    String? orderItemId,
  }) async {
    return remoteDataSource.submitReturn(
      id,
      reason,
      description: description,
      photos: photos,
      orderItemId: orderItemId,
    );
  }

  @override
  Future<StoreTrackingEntity> getOrderTracking(String id) async {
    final model = await remoteDataSource.getOrderTracking(id);
    return model.toEntity();
  }

  @override
  Future<StoreMembershipStatusEntity> getMembershipStatus() async {
    final model = await remoteDataSource.getMembershipStatus();
    return model.toEntity();
  }

  @override
  Future<List<StoreMembershipPlanEntity>> getMembershipPlans() async {
    final models = await remoteDataSource.getMembershipPlans();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StoreMembershipQuoteEntity> getMembershipQuote(String planId) async {
    final model = await remoteDataSource.getMembershipQuote(planId);
    return model.toEntity();
  }

  @override
  Future<StoreMembershipRenewResultEntity> renewMembershipWithCoins(
    String planId, [
    int? coins,
  ]) async {
    final model = await remoteDataSource.renewMembershipWithCoins(
      planId,
      coins,
    );
    return model.toEntity();
  }

  @override
  Future<List<StorePolicyEntity>> getStorePolicies() async {
    final models = await remoteDataSource.getStorePolicies();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StorePolicyEntity> getStorePolicy(String key) async {
    final model = await remoteDataSource.getStorePolicy(key);
    return model.toEntity();
  }
}
