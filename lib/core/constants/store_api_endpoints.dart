/// Store & E-Commerce Module API Endpoints
/// Separate endpoint registry for Peers Unity Coin Store feature.
class StoreApiEndpoints {
  StoreApiEndpoints._();

  // #1 - #2 Store Configuration & Banners
  static const String storeConfig = '/store/config';
  static const String storeBanners = '/store/banners';

  // #3 - #6 Customer Wallet & Ledger
  static const String wallet = '/wallet';
  static const String walletLedger = '/wallet/ledger';
  static const String walletSummary = '/wallet/summary';
  static const String walletStatus = '/wallet/status';

  // #7 - #11 Customer Catalog & Search
  static const String storeCategories = '/store/categories';
  static const String storeProducts = '/store/products';
  static String productDetail(String id) => '/store/products/$id';
  static const String featuredProducts = '/store/products/featured';
  static const String searchProducts = '/store/search';

  // #12 - #16 Customer Cart
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItem(String id) => '/cart/items/$id';
  static const String cartValidate = '/cart/validate';

  // #17 - #24 Delivery Address & Hub Pickup
  static const String addresses = '/addresses';
  static String addressDetail(String id) => '/addresses/$id';
  static const String checkServiceability = '/serviceability/check';
  static const String pickupPoints = '/pickup-points';
  static String pickupPointDetail(String id) => '/pickup-points/$id';

  // #25 - #27 Checkout & OTP Quotes
  static const String checkoutQuote = '/checkout/quote';
  static const String checkoutOtpSend = '/checkout/otp/send';
  static const String checkoutOtpVerify = '/checkout/otp/verify';

  // #28 - #35 Orders & Tracking
  static const String orders = '/orders';
  static String orderDetail(String id) => '/orders/$id';
  static String cancelOrder(String id) => '/orders/$id/cancel';
  static String orderStatusHistory(String id) => '/orders/$id/status-history';
  static String orderReceipt(String id) => '/orders/$id/receipt';
  static String orderTracking(String id) => '/orders/$id/tracking';
  static String submitReturn(String id) => '/orders/$id/return';
  static String orderSlip(String id) => '/orders/$id/slip';

  // #36 - #39 Returns & Refunds
  static const String returns = '/returns';
  static String returnDetail(String id) => '/returns/$id';
  static String cancelReturn(String id) => '/returns/$id/cancel';
  static String refundDetail(String id) => '/refunds/$id';

  // #40 - #43 Membership with Coins
  static const String membershipStatus = '/membership';
  static const String membershipPlans = '/membership/plans';
  static const String membershipQuote = '/membership/quote';
  static const String membershipRenew = '/membership/renew';

  // #44 - #46 Digital Library & Entitlements
  static const String digitalLibrary = '/library';
  static String digitalEntitlementDetail(String id) => '/library/$id';
  static String digitalSignedAccess(String id) => '/library/$id/access';

  // #49 - #53 Notifications & Devices
  static const String notifications = '/notifications';
  static String notificationDetail(String id) => '/notifications/$id';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String registerDevice = '/devices';
  static String deleteDevice(String id) => '/devices/$id';

  // #58 - #62 Support Tickets
  static const String supportTickets = '/support/tickets';
  static String supportTicketDetail(String id) => '/support/tickets/$id';
  static String supportTicketMessages(String id) =>
      '/support/tickets/$id/messages';
  static String closeSupportTicket(String id) => '/support/tickets/$id/close';

  // #63 - #64 Public Store Policies
  static const String storePolicies = '/store/policies';
  static String storePolicyDetail(String key) => '/store/policies/$key';

  // #65 - #70 Store Wishlists
  static const String storeWishlist = '/store/wishlist';
  static const String storeWishlistToggle = '/store/wishlist/toggle';
  static String storeWishlistCheck(String productId) =>
      '/store/wishlist/check/$productId';
  static String storeWishlistMoveToCart(String wishlistId) =>
      '/store/wishlist/$wishlistId/move-to-cart';
  static String storeWishlistRemoveByProduct(String productId) =>
      '/store/wishlist/product/$productId';
  static String storeWishlistRemoveById(String wishlistId) =>
      '/store/wishlist/$wishlistId';
}
