class StoreMembershipStatusEntity {
  final String status;
  final String membershipStatus;
  final String? endDate;
  final int daysRemaining;

  const StoreMembershipStatusEntity({
    required this.status,
    required this.membershipStatus,
    this.endDate,
    required this.daysRemaining,
  });

  bool get isActive =>
      status.toUpperCase() == 'ACTIVE' ||
      membershipStatus.toUpperCase() == 'ACTIVE';
}

class StoreMembershipPlanEntity {
  final String id;
  final String name;
  final int durationMonths;
  final int priceCoins;

  const StoreMembershipPlanEntity({
    required this.id,
    required this.name,
    required this.durationMonths,
    required this.priceCoins,
  });
}

class StoreMembershipQuoteEntity {
  final String planId;
  final String planName;
  final int durationMonths;
  final int priceCoins;
  final String newEndDate;
  final int walletBalance;
  final int shortfall;
  final bool canRenew;

  const StoreMembershipQuoteEntity({
    required this.planId,
    required this.planName,
    required this.durationMonths,
    required this.priceCoins,
    required this.newEndDate,
    required this.walletBalance,
    required this.shortfall,
    required this.canRenew,
  });
}

class StoreMembershipRenewResultEntity {
  final int coinsPaid;
  final String endDate;
  final String status;

  const StoreMembershipRenewResultEntity({
    required this.coinsPaid,
    required this.endDate,
    required this.status,
  });
}
