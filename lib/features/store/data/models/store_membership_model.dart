import '../../domain/entities/store_membership_entity.dart';

class StoreMembershipStatusModel {
  final String status;
  final String membershipStatus;
  final String? endDate;
  final int daysRemaining;

  const StoreMembershipStatusModel({
    required this.status,
    required this.membershipStatus,
    this.endDate,
    required this.daysRemaining,
  });

  factory StoreMembershipStatusModel.fromJson(Map<String, dynamic> json) {
    return StoreMembershipStatusModel(
      status: json['status']?.toString() ?? 'INACTIVE',
      membershipStatus: json['membership_status']?.toString() ?? 'inactive',
      endDate: json['end_date']?.toString(),
      daysRemaining: _parseInt(json['days_remaining']),
    );
  }

  StoreMembershipStatusEntity toEntity() => StoreMembershipStatusEntity(
        status: status,
        membershipStatus: membershipStatus,
        endDate: endDate,
        daysRemaining: daysRemaining,
      );

  static int _parseInt(dynamic val) {
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }
}

class StoreMembershipPlanModel {
  final String id;
  final String name;
  final int durationMonths;
  final int priceCoins;

  const StoreMembershipPlanModel({
    required this.id,
    required this.name,
    required this.durationMonths,
    required this.priceCoins,
  });

  factory StoreMembershipPlanModel.fromJson(Map<String, dynamic> json) {
    final nameStr = json['name']?.toString() ??
        json['title']?.toString() ??
        json['plan_name']?.toString() ??
        'VIP Membership';

    final rawDuration = json['duration_months'] ??
        json['duration'] ??
        json['months'] ??
        json['validity_months'] ??
        json['interval_count'] ??
        json['period_months'] ??
        json['interval'];
    int durationMonths = 0;
    if (rawDuration != null) {
      durationMonths = _parseInt(rawDuration);
    }
    if (durationMonths <= 0) {
      durationMonths = parseDurationFromName(nameStr);
    }

    final price = _parseInt(
      json['price_coins'] ??
          json['coins_price'] ??
          json['coins'] ??
          json['coin_price'] ??
          json['price'] ??
          json['coins_required'] ??
          json['cost_coins'] ??
          json['amount_coins'] ??
          0,
    );

    return StoreMembershipPlanModel(
      id: json['id']?.toString() ??
          json['plan_id']?.toString() ??
          json['membership_plan_id']?.toString() ??
          json['code']?.toString() ??
          '',
      name: nameStr,
      durationMonths: durationMonths > 0 ? durationMonths : 1,
      priceCoins: price,
    );
  }

  static int parseDurationFromName(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('1 month') ||
        lower.contains('one month') ||
        lower.contains('1month') ||
        lower.contains('monthly')) {
      return 1;
    }
    if (lower.contains('3 month') ||
        lower.contains('three month') ||
        lower.contains('quarterly')) {
      return 3;
    }
    if (lower.contains('6 month') ||
        lower.contains('six month') ||
        lower.contains('half year')) {
      return 6;
    }
    if (lower.contains('12 month') ||
        lower.contains('1 year') ||
        lower.contains('one year') ||
        lower.contains('yearly') ||
        lower.contains('annual')) {
      return 12;
    }
    final m = RegExp(r'(\d+)\s*(month|year|yr|mo)', caseSensitive: false)
        .firstMatch(lower);
    if (m != null) {
      final n = int.tryParse(m.group(1) ?? '1') ?? 1;
      return (m.group(2)?.toLowerCase().startsWith('y') ?? false) ? n * 12 : n;
    }
    return 1;
  }

  StoreMembershipPlanEntity toEntity() => StoreMembershipPlanEntity(
        id: id,
        name: name,
        durationMonths: durationMonths,
        priceCoins: priceCoins,
      );

  static int _parseInt(dynamic val) {
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }
}

class StoreMembershipQuoteModel {
  final String planId;
  final String planName;
  final int durationMonths;
  final int priceCoins;
  final String newEndDate;
  final int walletBalance;
  final int shortfall;
  final bool canRenew;

  const StoreMembershipQuoteModel({
    required this.planId,
    required this.planName,
    required this.durationMonths,
    required this.priceCoins,
    required this.newEndDate,
    required this.walletBalance,
    required this.shortfall,
    required this.canRenew,
  });

  factory StoreMembershipQuoteModel.fromJson(Map<String, dynamic> json) {
    final name = json['plan_name']?.toString() ??
        json['name']?.toString() ??
        json['title']?.toString() ??
        'VIP Membership';

    final rawDuration = json['duration_months'] ??
        json['duration'] ??
        json['months'] ??
        json['validity_months'] ??
        json['interval_count'];
    int duration = 0;
    if (rawDuration != null) {
      duration = _parseInt(rawDuration);
    }
    if (duration <= 0) {
      duration = StoreMembershipPlanModel.parseDurationFromName(name);
    }

    final price = _parseInt(
      json['price_coins'] ??
          json['coins_price'] ??
          json['coins'] ??
          json['coin_price'] ??
          json['price'] ??
          json['total_coins'] ??
          0,
    );
    final balance = _parseInt(
      json['wallet_balance'] ??
          json['user_coins'] ??
          json['balance'] ??
          json['coin_balance'] ??
          0,
    );
    final shortfallVal = _parseInt(
      json['shortfall'] ??
          json['coins_needed'] ??
          json['coins_shortfall'] ??
          (price > balance ? price - balance : 0),
    );

    return StoreMembershipQuoteModel(
      planId: json['plan_id']?.toString() ?? json['id']?.toString() ?? '',
      planName: name,
      durationMonths: duration > 0 ? duration : 1,
      priceCoins: price,
      newEndDate: json['new_end_date']?.toString() ??
          json['end_date']?.toString() ??
          json['valid_till']?.toString() ??
          '',
      walletBalance: balance,
      shortfall: shortfallVal,
      canRenew: json['can_renew'] == true || (balance >= price && price > 0),
    );
  }

  StoreMembershipQuoteEntity toEntity() => StoreMembershipQuoteEntity(
        planId: planId,
        planName: planName,
        durationMonths: durationMonths,
        priceCoins: priceCoins,
        newEndDate: newEndDate,
        walletBalance: walletBalance,
        shortfall: shortfall,
        canRenew: canRenew,
      );

  static int _parseInt(dynamic val) {
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }
}

class StoreMembershipRenewResultModel {
  final int coinsPaid;
  final String endDate;
  final String status;

  const StoreMembershipRenewResultModel({
    required this.coinsPaid,
    required this.endDate,
    required this.status,
  });

  factory StoreMembershipRenewResultModel.fromJson(Map<String, dynamic> json) {
    final ledger = json['ledger'] is Map ? json['ledger'] as Map : json;
    return StoreMembershipRenewResultModel(
      coinsPaid: _parseInt(
        ledger['coins_paid'] ??
            json['coins_paid'] ??
            json['coins'] ??
            json['price_coins'] ??
            0,
      ),
      endDate: (ledger['end_date'] ??
              json['end_date'] ??
              json['new_end_date'] ??
              '')
          .toString(),
      status: (ledger['status'] ?? json['status'] ?? 'ACTIVE').toString(),
    );
  }

  StoreMembershipRenewResultEntity toEntity() =>
      StoreMembershipRenewResultEntity(
        coinsPaid: coinsPaid,
        endDate: endDate,
        status: status,
      );

  static int _parseInt(dynamic val) {
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }
}
