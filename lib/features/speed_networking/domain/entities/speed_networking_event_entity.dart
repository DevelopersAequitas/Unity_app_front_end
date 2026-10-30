import 'package:equatable/equatable.dart';
import '../../../../core/utils/app_date_formatter.dart';

class SpeedNetworkingEventEntity extends Equatable {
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

  const SpeedNetworkingEventEntity({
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

  bool get isPaidEvent => (!isFree && (ticketPrice > 0 || isPaid)) || ticketPrice > 0;
  bool get userHasPaid =>
      isPaidEvent && (hasPaid || (!paymentRequired && isRegistered));
  String? get actionButtonLabel => actionButton?['label']?.toString();
  String? get actionButtonHelperText =>
      actionButton?['helper_text']?.toString();
  String? get actionButtonType => actionButton?['action_type']?.toString();
  bool get actionButtonEnabled => actionButton?['is_enabled'] != false;

  /// Start time converted from backend UTC to the device's local timezone.
  DateTime? get startDateTime {
    final raw = scheduledStartTime.trim().isNotEmpty
        ? scheduledStartTime.trim()
        : actualStartTime.trim();
    if (raw.isNotEmpty) {
      final parsed = _parseLocalOrUtc(raw);
      if (parsed != null) return parsed;
    }
    if (formattedStartAt != null && formattedStartAt!.trim().isNotEmpty) {
      return AppDateFormatter.parseEventDateTime(formattedStartAt!.trim());
    }
    return null;
  }

  DateTime? get endDateTime {
    if (scheduledEndTime.trim().isNotEmpty) {
      final parsedEnd = _parseLocalOrUtc(scheduledEndTime.trim());
      if (parsedEnd != null) return parsedEnd;
    }
    final start = startDateTime;
    if (start != null) {
      final durSec = durationSeconds ?? 0;
      final durMin = durationMinutes ?? 0;
      if (durSec > 0) return start.add(Duration(seconds: durSec));
      if (durMin > 0) return start.add(Duration(minutes: durMin));
    }
    return null;
  }

  static DateTime? _parseLocalOrUtc(String rawStr) {
    if (rawStr.isEmpty) return null;
    // Backend times are UTC; convert to the device's local timezone.
    final s = rawStr.trim().replaceAllMapped(
          RegExp(r'\.(\d{6})\d+'),
          (m) => '.${m.group(1)}',
        );
    return AppDateFormatter.parseEventDateTime(s);
  }

  bool get isEndedByTimeOrStatus {
    final s = status.toLowerCase().trim();
    if (s == 'completed' ||
        s == 'ended' ||
        s == 'closed' ||
        s == 'cancelled' ||
        s == 'finished' ||
        s == 'expired' ||
        actionButtonType?.toUpperCase() == 'EVENT_CLOSED') {
      return true;
    }
    final end = endDateTime;
    if (end != null && DateTime.now().isAfter(end)) {
      return true;
    }
    return false;
  }

  bool get isStartedByTime {
    if (isEndedByTimeOrStatus) return false;
    final start = startDateTime;
    if (start != null) {
      return !DateTime.now().isBefore(start);
    }
    final s = status.toLowerCase().trim();
    return s == 'live' || s == 'in_progress' || s == 'active' || s == 'started';
  }

  SpeedNetworkingEventEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? bannerUrl,
    String? status,
    int? roundDurationSeconds,
    int? breakDurationSeconds,
    int? totalRounds,
    int? currentRound,
    String? scheduledStartTime,
    String? actualStartTime,
    String? scheduledEndTime,
    String? formattedStartAt,
    int? durationMinutes,
    int? durationSeconds,
    int? participantsCount,
    bool? isRegistered,
    double? ticketPrice,
    String? amount,
    String? currency,
    bool? isPaid,
    bool? isFree,
    bool? hasPaid,
    bool? paymentRequired,
    String? paymentStatus,
    String? circleId,
    String? circleName,
    bool? circleRestricted,
    bool? canJoin,
    String? registrationId,
    Map<String, dynamic>? razorpayPayload,
    Map<String, dynamic>? actionButton,
  }) {
    return SpeedNetworkingEventEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      status: status ?? this.status,
      roundDurationSeconds: roundDurationSeconds ?? this.roundDurationSeconds,
      breakDurationSeconds: breakDurationSeconds ?? this.breakDurationSeconds,
      totalRounds: totalRounds ?? this.totalRounds,
      currentRound: currentRound ?? this.currentRound,
      scheduledStartTime: scheduledStartTime ?? this.scheduledStartTime,
      actualStartTime: actualStartTime ?? this.actualStartTime,
      scheduledEndTime: scheduledEndTime ?? this.scheduledEndTime,
      formattedStartAt: formattedStartAt ?? this.formattedStartAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      participantsCount: participantsCount ?? this.participantsCount,
      isRegistered: isRegistered ?? this.isRegistered,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      isPaid: isPaid ?? this.isPaid,
      isFree: isFree ?? this.isFree,
      hasPaid: hasPaid ?? this.hasPaid,
      paymentRequired: paymentRequired ?? this.paymentRequired,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      circleId: circleId ?? this.circleId,
      circleName: circleName ?? this.circleName,
      circleRestricted: circleRestricted ?? this.circleRestricted,
      canJoin: canJoin ?? this.canJoin,
      registrationId: registrationId ?? this.registrationId,
      razorpayPayload: razorpayPayload ?? this.razorpayPayload,
      actionButton: actionButton ?? this.actionButton,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    bannerUrl,
    status,
    roundDurationSeconds,
    breakDurationSeconds,
    totalRounds,
    currentRound,
    scheduledStartTime,
    actualStartTime,
    scheduledEndTime,
    formattedStartAt,
    durationMinutes,
    durationSeconds,
    participantsCount,
    isRegistered,
    ticketPrice,
    amount,
    currency,
    isPaid,
    isFree,
    hasPaid,
    paymentRequired,
    paymentStatus,
    circleId,
    circleName,
    circleRestricted,
    canJoin,
    registrationId,
    razorpayPayload,
    actionButton,
  ];
}
