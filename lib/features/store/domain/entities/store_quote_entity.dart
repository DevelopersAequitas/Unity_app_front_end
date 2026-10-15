import 'package:equatable/equatable.dart';

class StoreQuoteItemEntity extends Equatable {
  final String productVariantId;
  final String productName;
  final String? variantName;
  final int quantity;
  final int unitCoinPrice;
  final int totalCoins;

  const StoreQuoteItemEntity({
    required this.productVariantId,
    required this.productName,
    this.variantName,
    required this.quantity,
    required this.unitCoinPrice,
    required this.totalCoins,
  });

  @override
  List<Object?> get props => [
        productVariantId,
        productName,
        variantName,
        quantity,
        unitCoinPrice,
        totalCoins,
      ];
}

class StoreQuoteEntity extends Equatable {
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
  final List<StoreQuoteItemEntity> items;

  const StoreQuoteEntity({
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

  @override
  List<Object?> get props => [
        quoteId,
        quoteToken,
        deliveryType,
        shippingAddressId,
        pickupPointId,
        itemsCount,
        totalQuantity,
        subtotalCoins,
        deliveryChargeCoins,
        discountCoins,
        totalCoinsPayable,
        userAvailableCoins,
        earnedCoinsToDebit,
        bonusCoinsToDebit,
        coinShortfall,
        canProceed,
        otpRequired,
        otpChallengeId,
        expiresAt,
        validitySecondsRemaining,
        items,
      ];
}
