import 'package:equatable/equatable.dart';

class StoreWalletEntity extends Equatable {
  final String userId;
  final int balance;
  final int earnedBalance;
  final int bonusBalance;
  final int lockedBalance;
  final int lifetimeEarned;
  final int lifetimeSpent;
  final String walletState; // ACTIVE, FROZEN, CLOSED
  final bool isFrozen;
  final String? freezeReason;
  final bool canTransact;
  final bool canRedeemStore;
  final int dailySpendLimitCoins;
  final int dailySpentTodayCoins;
  final int remainingDailyLimitCoins;

  const StoreWalletEntity({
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

  @override
  List<Object?> get props => [
        userId,
        balance,
        earnedBalance,
        bonusBalance,
        lockedBalance,
        lifetimeEarned,
        lifetimeSpent,
        walletState,
        isFrozen,
        freezeReason,
        canTransact,
        canRedeemStore,
        dailySpendLimitCoins,
        dailySpentTodayCoins,
        remainingDailyLimitCoins,
      ];
}
