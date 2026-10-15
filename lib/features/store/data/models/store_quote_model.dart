import 'dart:math';
import '../../domain/entities/store_quote_entity.dart';
import 'store_order_model.dart';

class StoreQuoteItemModel {
  final String productVariantId;
  final String productName;
  final String? variantName;
  final int quantity;
  final int unitCoinPrice;
  final int totalCoins;

  const StoreQuoteItemModel({
    required this.productVariantId,
    required this.productName,  
    this.variantName,
    required this.quantity,
    required this.unitCoinPrice,
    required this.totalCoins,
  });

  factory StoreQuoteItemModel.fromJson(Map<String, dynamic> json) {
    final qty = (json['quantity'] as num?)?.toInt() ??
        (json['qty'] as num?)?.toInt() ??
        1;
    final unitPrice = (json['unit_coin_price'] as num?)?.toInt() ??
        (json['unit_coins'] as num?)?.toInt() ??
        (json['coin_price'] as num?)?.toInt() ??
        (json['coins'] as num?)?.toInt() ??
        0;
    final total = (json['total_coins'] as num?)?.toInt() ??
        (json['total_item_coins'] as num?)?.toInt() ??
        (json['coins'] as num?)?.toInt() ??
        (unitPrice * qty);
    final pName = StoreOrderItemModel.formatProductDisplayName(
      json['product_name'] ??
          json['title'] ??
          json['name'] ??
          (json['product'] is Map ? json['product']['title'] : json['product']),
    );

    final vName = StoreOrderItemModel.formatVariantDisplay(
      json['variant_name'] ?? json['variant'] ?? json['attributes'],
    );

    return StoreQuoteItemModel(
      productVariantId: json['product_variant_id']?.toString() ??
          json['variant_id']?.toString() ??
          json['product_id']?.toString() ??
          '',
      productName: pName,
      variantName: vName,
      quantity: qty,
      unitCoinPrice: unitPrice,
      totalCoins: total,
    );
  }

  StoreQuoteItemEntity toEntity() {
    return StoreQuoteItemEntity(
      productVariantId: productVariantId,
      productName: productName,
      variantName: variantName,
      quantity: quantity,
      unitCoinPrice: unitCoinPrice,
      totalCoins: totalCoins,
    );
  }
}

class StoreQuoteModel {
  final String quoteId;
  final String quoteToken;
  final String deliveryType;
  final String? shippingAddressId;
  final String? pickupPointId;
  final int itemsCount;
  final int totalQuantity;
  final int subtotalCoins;
  final int deliveryChargeCoins;
  final int discountCoins;
  final int totalCoinsPayable;
  final int userAvailableCoins;
  final int earnedCoinsToDebit;
  final int bonusCoinsToDebit;
  final int coinShortfall;
  final bool canProceed;
  final bool otpRequired;
  final String? otpChallengeId;
  final DateTime? expiresAt;
  final int validitySecondsRemaining;
  final List<StoreQuoteItemModel> items;

  const StoreQuoteModel({
    required this.quoteId,
    required this.quoteToken,
    required this.deliveryType,
    this.shippingAddressId,
    this.pickupPointId,
    required this.itemsCount,
    required this.totalQuantity,
    required this.subtotalCoins,
    required this.deliveryChargeCoins,
    required this.discountCoins,
    required this.totalCoinsPayable,
    required this.userAvailableCoins,
    required this.earnedCoinsToDebit,
    required this.bonusCoinsToDebit,
    required this.coinShortfall,
    required this.canProceed,
    required this.otpRequired,
    this.otpChallengeId,
    this.expiresAt,
    required this.validitySecondsRemaining,
    required this.items,
  });

  factory StoreQuoteModel.fromJson(Map<String, dynamic> json) {
    final rawSplit = json['coin_split'] ?? json['split'];
    final split = rawSplit is Map ? Map<String, dynamic>.from(rawSplit) : <String, dynamic>{};
    final rawItems = json['items'] as List? ?? json['quote_items'] as List? ?? [];
    final parsedItems = rawItems
        .whereType<Map>()
        .map((m) => StoreQuoteItemModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    final int itemsSubtotal = parsedItems.fold<int>(0, (sum, i) => sum + i.totalCoins);

    final int subtotal = (json['subtotal_coins'] as num?)?.toInt() ??
        (json['subtotal'] as num?)?.toInt() ??
        (json['items_coins'] as num?)?.toInt() ??
        (json['items_subtotal_coins'] as num?)?.toInt() ??
        itemsSubtotal;

    final int deliveryCharge = (json['delivery_charge_coins'] as num?)?.toInt() ??
        (json['delivery_charge'] as num?)?.toInt() ??
        (json['shipping_fee_coins'] as num?)?.toInt() ??
        (json['shipping_charge'] as num?)?.toInt() ??
        (json['delivery_coins'] as num?)?.toInt() ??
        0;

    final int discount = (json['discount_coins'] as num?)?.toInt() ??
        (json['discount'] as num?)?.toInt() ??
        0;

    final int? rawPayable = (json['total_coins_payable'] as num?)?.toInt() ??
        (json['total_coins_paid'] as num?)?.toInt() ??
        (json['total_coins'] as num?)?.toInt() ??
        (json['total_payable_coins'] as num?)?.toInt() ??
        (json['payable_coins'] as num?)?.toInt() ??
        (json['total_payable'] as num?)?.toInt() ??
        (json['total_amount_coins'] as num?)?.toInt() ??
        (json['total'] as num?)?.toInt();

    final int payable = (rawPayable != null && rawPayable > 0)
        ? rawPayable
        : max(0, subtotal + deliveryCharge - discount);

    final int available = (json['user_available_coins'] as num?)?.toInt() ??
        (json['available_coins'] as num?)?.toInt() ??
        (json['wallet_balance'] as num?)?.toInt() ??
        (json['wallet_coins'] as num?)?.toInt() ??
        (json['coins'] as num?)?.toInt() ??
        0;

    final int shortfall = (json['coin_shortfall'] as num?)?.toInt() ??
        (json['shortfall'] as num?)?.toInt() ??
        (json['shortfall_coins'] as num?)?.toInt() ??
        (available > 0 && available < payable ? (payable - available) : 0);

    final bool rawCanProceed = json['can_proceed'] == true ||
        json['can_proceed'] == 1 ||
        json['can_proceed'] == 'true' ||
        json['can_proceed'] == '1';

    final bool canProceed = rawCanProceed ||
        (json['can_proceed'] == null && shortfall <= 0);

    return StoreQuoteModel(
      quoteId: json['quote_id']?.toString() ?? json['id']?.toString() ?? '',
      quoteToken: json['quote_token']?.toString() ?? json['token']?.toString() ?? '',
      deliveryType: json['delivery_type']?.toString() ?? json['delivery_mode']?.toString() ?? 'DELIVERY',
      shippingAddressId: json['shipping_address_id']?.toString() ?? json['address_id']?.toString(),
      pickupPointId: json['pickup_point_id']?.toString(),
      itemsCount: (json['items_count'] as num?)?.toInt() ?? parsedItems.length,
      totalQuantity: (json['total_quantity'] as num?)?.toInt() ??
          (parsedItems.isNotEmpty ? parsedItems.fold<int>(0, (s, i) => s + i.quantity) : 1),
      subtotalCoins: subtotal,
      deliveryChargeCoins: deliveryCharge,
      discountCoins: discount,
      totalCoinsPayable: payable,
      userAvailableCoins: available,
      earnedCoinsToDebit: (split['earned_coins_to_debit'] as num?)?.toInt() ??
          (split['earned_coins'] as num?)?.toInt() ??
          (json['earned_coins_to_debit'] as num?)?.toInt() ?? 0,
      bonusCoinsToDebit: (split['bonus_coins_to_debit'] as num?)?.toInt() ??
          (split['bonus_coins'] as num?)?.toInt() ??
          (json['bonus_coins_to_debit'] as num?)?.toInt() ?? 0,
      coinShortfall: shortfall,
      canProceed: canProceed,
      otpRequired: json['otp_required'] == true || json['otp_required'] == 1 || json['otp_required'] == 'true',
      otpChallengeId: json['otp_challenge_id']?.toString(),
      expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at'].toString()) : null,
      validitySecondsRemaining: (json['validity_seconds_remaining'] as num?)?.toInt() ?? 900,
      items: parsedItems,
    );
  }

  StoreQuoteEntity toEntity() {
    return StoreQuoteEntity(
      quoteId: quoteId,
      quoteToken: quoteToken,
      deliveryType: deliveryType,
      shippingAddressId: shippingAddressId,
      pickupPointId: pickupPointId,
      itemsCount: itemsCount,
      totalQuantity: totalQuantity,
      subtotalCoins: subtotalCoins,
      deliveryChargeCoins: deliveryChargeCoins,
      discountCoins: discountCoins,
      totalCoinsPayable: totalCoinsPayable,
      userAvailableCoins: userAvailableCoins,
      earnedCoinsToDebit: earnedCoinsToDebit,
      bonusCoinsToDebit: bonusCoinsToDebit,
      coinShortfall: coinShortfall,
      canProceed: canProceed,
      otpRequired: otpRequired,
      otpChallengeId: otpChallengeId,
      expiresAt: expiresAt,
      validitySecondsRemaining: validitySecondsRemaining,
      items: items.map((i) => i.toEntity()).toList(),
    );
  }
}
