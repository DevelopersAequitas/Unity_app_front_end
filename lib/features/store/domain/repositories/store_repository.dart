import '../entities/store_address_entity.dart';
import '../entities/store_banner_entity.dart';
import '../entities/store_cart_entity.dart';
import '../entities/store_category_entity.dart';
import '../entities/store_config_entity.dart';
import '../entities/store_home_data_entity.dart';
import '../entities/store_membership_entity.dart';
import '../entities/store_order_entity.dart';
import '../entities/store_pickup_point_entity.dart';
import '../entities/store_policy_entity.dart';
import '../entities/store_product_entity.dart';
import '../entities/store_quote_entity.dart';
import '../entities/store_tracking_entity.dart';
import '../entities/store_wallet_entity.dart';

abstract class StoreRepository {
  Future<StoreConfigEntity> getStoreConfig();
  Future<List<StoreBannerEntity>> getStoreBanners({int page = 1, int perPage = 10});
  Future<StoreWalletEntity> getWalletBalance();
  Future<List<StoreCategoryEntity>> getCategories();
  Future<List<StoreProductEntity>> getProducts({
    String? categoryId,
    String? type,
    int? minCoins,
    int? maxCoins,
    String? sort,
    String? query,
    int page = 1,
    int perPage = 20,
  });
  Future<List<StoreProductEntity>> getFeaturedProducts();
  Future<StoreProductEntity> getProductDetail(String id);
  Future<StoreHomeDataEntity> getStoreHomeData();

  // Cart operations
  Future<StoreCartEntity> getCart();
  Future<StoreCartEntity> addToCart({
    required String productId,
    String? variantId,
    int quantity = 1,
  });
  Future<StoreCartEntity> updateCartItemQuantity(String cartItemId, int quantity);
  Future<StoreCartEntity> removeCartItem(String cartItemId);
  Future<bool> validateCart();

  // Address & Pickup
  Future<List<StoreAddressEntity>> getAddresses();
  Future<StoreAddressEntity> createAddress(StoreAddressEntity address);
  Future<List<StorePickupPointEntity>> getPickupPoints(String? pincode);

  // Quote & OTP
  Future<StoreQuoteEntity> createCheckoutQuote({
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
  });
  Future<Map<String, dynamic>> sendCheckoutOtp(String quoteId);
  Future<String> verifyCheckoutOtp(String challengeId, String otp);

  // Orders & Tracking
  Future<StoreOrderEntity> placeOrder({
    required String quoteId,
    required String quoteToken,
    required String deliveryType,
    String? addressId,
    String? pickupPointId,
    String? verificationToken,
  });
  Future<List<StoreOrderEntity>> getOrders({
    int page = 1,
    int perPage = 20,
    String? status,
  });
  Future<StoreOrderEntity> getOrderDetail(String id);
  Future<bool> cancelOrder(String id, String reason);
  Future<bool> submitReturn(
    String id,
    String reason, {
    String? description,
    List<String>? photos,
    String? orderItemId,
  });
  Future<StoreTrackingEntity> getOrderTracking(String id);

  // Membership with Coins (#40 - #43)
  Future<StoreMembershipStatusEntity> getMembershipStatus();
  Future<List<StoreMembershipPlanEntity>> getMembershipPlans();
  Future<StoreMembershipQuoteEntity> getMembershipQuote(String planId);
  Future<StoreMembershipRenewResultEntity> renewMembershipWithCoins(String planId, [int? coins]);

  // Store Policies (#63 - #64)
  Future<List<StorePolicyEntity>> getStorePolicies();
  Future<StorePolicyEntity> getStorePolicy(String key);
}
