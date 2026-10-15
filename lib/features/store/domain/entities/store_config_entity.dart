import 'package:equatable/equatable.dart';

class StoreConfigEntity extends Equatable {
  final bool storeEnabled;
  final bool maintenanceMode;
  final String? maintenanceMessage;
  final String minimumAppVersion;
  final String latestAppVersion;
  final bool currentAppVersionSupported;
  final bool forceUpdateRequired;
  final int coinBalance;
  final int earnedCoins;
  final int bonusCoins;
  final int lockedCoins;
  final int spendableCoins;
  final int deliveryMinimumCoins;
  final int freeDeliveryCoinsThreshold;
  final int standardDeliveryChargeCoins;
  final bool pickupAvailable;
  final int pickupHoldDays;
  final int returnWindowDays;
  final int maxQuantityPerPeerMonth;
  final int otpRequiredCoinThreshold;
  final String currencyName;
  final String currencySymbol;
  final String supportEmail;
  final String supportPhone;
  final int minMemberCoinsToBuy;
  final int minOrderCoins;

  const StoreConfigEntity({
    required this.storeEnabled,
    required this.maintenanceMode,
    this.maintenanceMessage,
    required this.minimumAppVersion,
    required this.latestAppVersion,
    required this.currentAppVersionSupported,
    required this.forceUpdateRequired,
    required this.coinBalance,
    required this.earnedCoins,
    required this.bonusCoins,
    required this.lockedCoins,
    required this.spendableCoins,
    required this.deliveryMinimumCoins,
    required this.freeDeliveryCoinsThreshold,
    required this.standardDeliveryChargeCoins,
    required this.pickupAvailable,
    required this.pickupHoldDays,
    required this.returnWindowDays,
    required this.maxQuantityPerPeerMonth,
    required this.otpRequiredCoinThreshold,
    required this.currencyName,
    required this.currencySymbol,
    required this.supportEmail,
    required this.supportPhone,
    this.minMemberCoinsToBuy = 0,
    this.minOrderCoins = 0,
  });

  @override
  List<Object?> get props => [
        storeEnabled,
        maintenanceMode,
        maintenanceMessage,
        minimumAppVersion,
        latestAppVersion,
        currentAppVersionSupported,
        forceUpdateRequired,
        coinBalance,
        earnedCoins,
        bonusCoins,
        lockedCoins,
        spendableCoins,
        deliveryMinimumCoins,
        freeDeliveryCoinsThreshold,
        standardDeliveryChargeCoins,
        pickupAvailable,
        pickupHoldDays,
        returnWindowDays,
        maxQuantityPerPeerMonth,
        otpRequiredCoinThreshold,
        currencyName,
        currencySymbol,
        supportEmail,
        supportPhone,
        minMemberCoinsToBuy,
        minOrderCoins,
      ];
}
