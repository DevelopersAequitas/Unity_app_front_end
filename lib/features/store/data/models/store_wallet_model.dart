import '../../domain/entities/store_wallet_entity.dart';

class StoreWalletModel {
  final String userId;
  final int balance;
  final int earnedBalance;
  final int bonusBalance;
  final int lockedBalance;
  final int lifetimeEarned;
  final int lifetimeSpent;
  final String walletState;
  final bool isFrozen;
  final String? freezeReason;
  final bool canTransact;
  final bool canRedeemStore;
  final int dailySpendLimitCoins;
  final int dailySpentTodayCoins;
  final int remainingDailyLimitCoins;

  const StoreWalletModel({
    required this.userId,
    required this.balance,
    required this.earnedBalance,
    required this.bonusBalance,
    required this.lockedBalance,
    required this.lifetimeEarned,
    required this.lifetimeSpent,
    required this.walletState,
    required this.isFrozen,
    this.freezeReason,
    this.canTransact = true,
    this.canRedeemStore = true,
    this.dailySpendLimitCoins = 500000,
    this.dailySpentTodayCoins = 0,
    this.remainingDailyLimitCoins = 500000,
  });

  factory StoreWalletModel.fromJson(Map<String, dynamic> json) {
    return StoreWalletModel(
      userId: json['user_id']?.toString() ?? '',
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      earnedBalance: (json['earned_balance'] as num?)?.toInt() ?? 0,
      bonusBalance: (json['bonus_balance'] as num?)?.toInt() ?? 0,
      lockedBalance: (json['locked_balance'] as num?)?.toInt() ?? 0,
      lifetimeEarned: (json['lifetime_earned'] as num?)?.toInt() ?? 0,
      lifetimeSpent: (json['lifetime_spent'] as num?)?.toInt() ?? 0,
      walletState: json['wallet_state']?.toString() ?? 'ACTIVE',
      isFrozen: json['is_frozen'] == true,
      freezeReason: json['freeze_reason']?.toString(),
      canTransact: json['can_transact'] != false,
      canRedeemStore: json['can_redeem_store'] != false,
      dailySpendLimitCoins:
          (json['daily_spend_limit_coins'] as num?)?.toInt() ?? 500000,
      dailySpentTodayCoins:
          (json['daily_spent_today_coins'] as num?)?.toInt() ?? 0,
      remainingDailyLimitCoins:
          (json['remaining_daily_limit_coins'] as num?)?.toInt() ?? 500000,
    );
  }

  StoreWalletEntity toEntity() {
    return StoreWalletEntity(
      userId: userId,
      balance: balance,
      earnedBalance: earnedBalance,
      bonusBalance: bonusBalance,
      lockedBalance: lockedBalance,
      lifetimeEarned: lifetimeEarned,
      lifetimeSpent: lifetimeSpent,
      walletState: walletState,
      isFrozen: isFrozen,
      freezeReason: freezeReason,
      canTransact: canTransact,
      canRedeemStore: canRedeemStore,
      dailySpendLimitCoins: dailySpendLimitCoins,
      dailySpentTodayCoins: dailySpentTodayCoins,
      remainingDailyLimitCoins: remainingDailyLimitCoins,
    );
  }
}
