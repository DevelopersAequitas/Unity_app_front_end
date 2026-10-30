import '../../../../core/utils/app_date_formatter.dart';

class SpeedNetworkingEventModel {
  final String id;
  final String title;
  final String description;
  final String bannerUrl;
  final String status;
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int totalRounds;
  final int currentRound;
  final String scheduledStartTime;
  final String actualStartTime;
  final String scheduledEndTime;
  final String? formattedStartAt;
  final int? durationMinutes;
  final int? durationSeconds;
  final int participantsCount;
  final bool isRegistered;
  final double ticketPrice;
  final String amount;
  final String currency;
  final bool isPaid;
  final bool isFree;
  final bool hasPaid;
  final bool paymentRequired;
  final String paymentStatus;
  final String? circleId;
  final String? circleName;
  final bool circleRestricted;
  final bool canJoin;
  final String? registrationId;
  final Map<String, dynamic>? razorpayPayload;
  final Map<String, dynamic>? actionButton;

  SpeedNetworkingEventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.bannerUrl,
    required this.status,
    required this.roundDurationSeconds,
    required this.breakDurationSeconds,
    required this.totalRounds,
    required this.currentRound,
    required this.scheduledStartTime,
    required this.actualStartTime,
    this.scheduledEndTime = '',
    this.formattedStartAt,
    this.durationMinutes,
    this.durationSeconds,
    required this.participantsCount,
    required this.isRegistered,
    this.ticketPrice = 0.0,
    this.amount = '0.00',
    this.currency = 'INR',
    this.isPaid = false,
    this.isFree = true,
    this.hasPaid = false,
    this.paymentRequired = false,
    this.paymentStatus = 'free',
    this.circleId,
    this.circleName,
    this.circleRestricted = false,
    this.canJoin = true,
    this.registrationId,
    this.razorpayPayload,
    this.actionButton,
  });

  factory SpeedNetworkingEventModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['ticket_price'] ?? json['price'] ?? json['amount'];
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    final isFree = json['is_free'] == true ||
        json['is_free'] == 1 ||
        json['is_free'] == '1' ||
        (price == 0 && json['is_free'] != false);

    final hasPaid = json['has_paid'] == true ||
        json['has_paid'] == 1 ||
        json['has_paid'] == '1' ||
        json['has_paid'] == 'true' ||
        json['payment_status'] == 'paid' ||
        json['payment_status'] == 'completed';

    final isPaid = json['is_paid'] == true ||
        json['is_paid'] == 1 ||
        json['is_paid'] == '1' ||
        json['is_paid'] == 'true' ||
        !isFree ||
        price > 0;

    final isRegistered = json['is_registered'] == true ||
        json['is_registered'] == 1 ||
        json['is_registered'] == '1' ||
        json['is_registered'] == 'true' ||
        json['registered'] == true;

    final actionButton = json['action_button'] is Map<String, dynamic>
        ? json['action_button'] as Map<String, dynamic>
        : null;

    final isActionPay = actionButton?['action_type']?.toString().toUpperCase() == 'PAY_AND_JOIN';

    final paymentReq = isActionPay ||
        json['payment_required'] == true ||
        json['payment_required'] == 1 ||
        json['payment_required'] == '1' ||
        json['payment_required'] == 'true' ||
        json['requires_payment'] == true ||
        json['requires_payment'] == 1 ||
        json['requires_payment'] == '1' ||
        json['requires_payment'] == 'true' ||
        (price > 0 && !hasPaid);

    final canJoin = json['can_join'] == true ||
        (json['can_join'] != false && !paymentReq && json['circle_restricted'] != true);

    Map<String, dynamic>? razorpayPayload;
    if (json['razorpay'] is Map<String, dynamic>) {
      razorpayPayload = Map<String, dynamic>.from(json['razorpay'] as Map);
      if (razorpayPayload['key'] == null && razorpayPayload['key_id'] != null) {
        razorpayPayload['key'] = razorpayPayload['key_id'];
      }
      if (razorpayPayload['key_id'] == null && razorpayPayload['key'] != null) {
        razorpayPayload['key_id'] = razorpayPayload['key'];
      }
    }

    final formattedStartAt = json['formatted_start_at']?.toString() ??
        json['formatted_start_time']?.toString() ??
        json['start_time_formatted']?.toString();

    final durMin = _parseInt(json['duration_minutes'] ??
        json['event_duration_minutes'] ??
        json['duration_in_minutes'] ??
        json['duration']);
    final durSec = _parseInt(
        json['duration_seconds'] ?? json['event_duration_seconds']);

    // Prefer UTC ISO timestamp (converted to device-local later); the
    // timezone-less formatted string is only a last-resort fallback.
    final isoStart = (json['scheduled_start_time'] ??
            json['start_at'] ??
            json['starts_at'] ??
            json['start_time'] ??
            json['start_datetime'] ??
            '')
        .toString()
        .trim();
    final startRaw =
        isoStart.isNotEmpty ? isoStart : (formattedStartAt ?? '').trim();

    return SpeedNetworkingEventModel(
      id: json['id']?.toString() ?? json['event_id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['event_title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      bannerUrl: json['banner_url']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      roundDurationSeconds:
          _parseInt(json['round_duration_seconds']) ?? 180,
      breakDurationSeconds:
          _parseInt(json['break_duration_seconds']) ?? 20,
      totalRounds: _parseInt(json['total_rounds']) ?? 0,
      currentRound: _parseInt(json['current_round']) ?? 0,
      scheduledStartTime: startRaw,
      actualStartTime: json['actual_start_time']?.toString() ?? '',
      scheduledEndTime: _resolveScheduledEndTime(
        json,
        startStr: startRaw,
        durationSec: durSec,
        durationMin: durMin,
      ),
      formattedStartAt: formattedStartAt,
      durationMinutes: durMin,
      durationSeconds: durSec,
      participantsCount: _parseInt(json['participants_count']) ?? 0,
      isRegistered: isRegistered,
      ticketPrice: price,
      amount: json['amount']?.toString() ?? price.toStringAsFixed(2),
      currency: json['currency']?.toString() ?? 'INR',
      isPaid: isPaid,
      isFree: isFree,
      hasPaid: hasPaid,
      paymentRequired: paymentReq,
      paymentStatus: json['payment_status']?.toString() ??
          (hasPaid ? 'paid' : (price > 0 ? 'pending' : 'free')),
      circleId: json['circle_id']?.toString(),
      circleName: json['circle_name']?.toString(),
      circleRestricted: json['circle_restricted'] == true,
      canJoin: canJoin,
      registrationId: json['registration_id']?.toString(),
      razorpayPayload: razorpayPayload,
      actionButton: actionButton,
    );
  }

  static String _resolveScheduledEndTime(
    Map<String, dynamic> json, {
    String? startStr,
    int? durationSec,
    int? durationMin,
  }) {
    // 1. Prioritize direct scheduled end time from API (end_at or scheduled_end_time)
    final direct = (json['end_at'] ??
            json['scheduled_end_time'] ??
            json['actual_end_time'] ??
            json['ends_at'] ??
            json['end_time'] ??
            json['end_datetime'] ??
            json['ended_at'] ??
            '')
        .toString()
        .trim();
    if (direct.isNotEmpty && direct != 'null') {
      return direct;
    }

    // 2. Fallback to start + duration only if API does not specify end time
    final durSec = durationSec ??
        _parseInt(json['duration_seconds'] ?? json['event_duration_seconds']);
    final durMin = durationMin ??
        _parseInt(
          json['duration_minutes'] ??
              json['event_duration_minutes'] ??
              json['duration_in_minutes'] ??
              json['duration'],
        );

    final startRaw = (startStr != null && startStr.trim().isNotEmpty)
        ? startStr.trim()
        : (json['formatted_start_at'] ??
                json['start_at'] ??
                json['scheduled_start_time'] ??
                json['actual_start_time'] ??
                json['starts_at'] ??
                '')
            .toString()
            .trim();

    if (startRaw.isNotEmpty &&
        ((durSec != null && durSec > 0) || (durMin != null && durMin > 0))) {
      final startDt = AppDateFormatter.parseEventDateTime(startRaw) ??
          DateTime.tryParse(startRaw);
      if (startDt != null) {
        if (durSec != null && durSec > 0) {
          return startDt.add(Duration(seconds: durSec)).toUtc().toIso8601String();
        }
        if (durMin != null && durMin > 0) {
          return startDt.add(Duration(minutes: durMin)).toUtc().toIso8601String();
        }
      }
    }

    return '';
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'banner_url': bannerUrl,
      'status': status,
      'round_duration_seconds': roundDurationSeconds,
      'break_duration_seconds': breakDurationSeconds,
      'total_rounds': totalRounds,
      'current_round': currentRound,
      'scheduled_start_time': scheduledStartTime,
      'actual_start_time': actualStartTime,
      'scheduled_end_time': scheduledEndTime,
      'formatted_start_at': formattedStartAt,
      'duration_minutes': durationMinutes,
      'duration_seconds': durationSeconds,
      'participants_count': participantsCount,
      'is_registered': isRegistered,
      'ticket_price': ticketPrice,
      'amount': amount,
      'currency': currency,
      'is_paid': isPaid,
      'payment_required': paymentRequired,
      'payment_status': paymentStatus,
      'circle_id': circleId,
      'circle_name': circleName,
      'circle_restricted': circleRestricted,
      'can_join': canJoin,
      'registration_id': registrationId,
      'razorpay': razorpayPayload,
    };
  }
}
