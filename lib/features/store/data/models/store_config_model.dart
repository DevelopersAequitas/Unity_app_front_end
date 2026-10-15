import '../../domain/entities/store_config_entity.dart';
import 'store_banner_model.dart';

class StoreConfigModel {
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
  final List<StoreBannerModel> banners;

  const StoreConfigModel({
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
    this.banners = const [],
  });

  factory StoreConfigModel.fromJson(Map<String, dynamic> json) {
    return StoreConfigModel(
      storeEnabled: json['store_enabled'] == true,
      maintenanceMode: json['maintenance_mode'] == true,
      maintenanceMessage: json['maintenance_message']?.toString(),
      minimumAppVersion: json['minimum_app_version']?.toString() ?? '1.0.0',
      latestAppVersion: json['latest_app_version']?.toString() ?? '1.0.0',
      currentAppVersionSupported:
          json['current_app_version_supported'] != false,
      forceUpdateRequired: json['force_update_required'] == true,
      coinBalance: (json['coin_balance'] as num?)?.toInt() ?? 0,
      earnedCoins: (json['earned_coins'] as num?)?.toInt() ?? 0,
      bonusCoins: (json['bonus_coins'] as num?)?.toInt() ?? 0,
      lockedCoins: (json['locked_coins'] as num?)?.toInt() ?? 0,
      spendableCoins: (json['spendable_coins'] as num?)?.toInt() ?? 0,
      deliveryMinimumCoins:
          (json['delivery_minimum_coins'] as num?)?.toInt() ?? 0,
      freeDeliveryCoinsThreshold:
          (json['free_delivery_coins_threshold'] as num?)?.toInt() ?? 0,
      standardDeliveryChargeCoins:
          (json['standard_delivery_charge_coins'] as num?)?.toInt() ?? 0,
      pickupAvailable: json['pickup_available'] != false,
      pickupHoldDays: (json['pickup_hold_days'] as num?)?.toInt() ?? 7,
      returnWindowDays: (json['return_window_days'] as num?)?.toInt() ?? 7,
      maxQuantityPerPeerMonth:
          (json['max_quantity_per_peer_month'] as num?)?.toInt() ?? 5,
      otpRequiredCoinThreshold:
          (json['otp_required_coin_threshold'] as num?)?.toInt() ?? 50000,
      currencyName: json['currency_name']?.toString() ?? 'Unity Coin',
      currencySymbol: json['currency_symbol']?.toString() ?? 'UC',
      supportEmail: json['support_email']?.toString() ?? '',
      supportPhone: json['support_phone']?.toString() ?? '',
      minMemberCoinsToBuy:
          (json['min_member_coins_to_buy'] as num?)?.toInt() ??
          (json['min_coins_to_buy'] as num?)?.toInt() ??
          (json['min_member_balance'] as num?)?.toInt() ??
          0,
      minOrderCoins: (json['min_order_total_coins'] as num?)?.toInt() ??
          (json['min_order_coins'] as num?)?.toInt() ??
          (json['minimum_order_coins'] as num?)?.toInt() ??
          (json['min_order_value_coins'] as num?)?.toInt() ??
          (json['min_order_value'] as num?)?.toInt() ??
          0,
      banners: (json['banners'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((b) => StoreBannerModel.fromJson(b))
              .toList() ??
          const [],
    );
  }

  StoreConfigEntity toEntity() {
    return StoreConfigEntity(
      storeEnabled: storeEnabled,
      maintenanceMode: maintenanceMode,
      maintenanceMessage: maintenanceMessage,
      minimumAppVersion: minimumAppVersion,
      latestAppVersion: latestAppVersion,
      currentAppVersionSupported: currentAppVersionSupported,
      forceUpdateRequired: forceUpdateRequired,
      coinBalance: coinBalance,
      earnedCoins: earnedCoins,
      bonusCoins: bonusCoins,
      lockedCoins: lockedCoins,
      spendableCoins: spendableCoins,
      deliveryMinimumCoins: deliveryMinimumCoins,
      freeDeliveryCoinsThreshold: freeDeliveryCoinsThreshold,
      standardDeliveryChargeCoins: standardDeliveryChargeCoins,
      pickupAvailable: pickupAvailable,
      pickupHoldDays: pickupHoldDays,
      returnWindowDays: returnWindowDays,
      maxQuantityPerPeerMonth: maxQuantityPerPeerMonth,
      otpRequiredCoinThreshold: otpRequiredCoinThreshold,
      currencyName: currencyName,
      currencySymbol: currencySymbol,
      supportEmail: supportEmail,
      supportPhone: supportPhone,
      minMemberCoinsToBuy: minMemberCoinsToBuy,
      minOrderCoins: minOrderCoins,
    );
  }
}
