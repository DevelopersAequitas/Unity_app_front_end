import 'package:equatable/equatable.dart';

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
  final String? scheduledEndTime;
  final String? actualEndTime;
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
    this.scheduledEndTime,
    this.actualEndTime,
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

  bool get isPaidEvent => !isFree || ticketPrice > 0 || isPaid;
  bool get userHasPaid => hasPaid || (!paymentRequired && isPaidEvent && isRegistered);
  String? get actionButtonLabel => actionButton?['label']?.toString();
  String? get actionButtonHelperText => actionButton?['helper_text']?.toString();
  String? get actionButtonType => actionButton?['action_type']?.toString();
  bool get actionButtonEnabled => actionButton?['is_enabled'] != false;
  bool get isCompletedOrEnded =>
      status.toLowerCase() == 'completed' ||
      (actualEndTime != null && actualEndTime!.isNotEmpty) ||
      (scheduledEndTime != null &&
          DateTime.tryParse(scheduledEndTime!)?.isBefore(DateTime.now()) == true);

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
    String? actualEndTime,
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
      actualEndTime: actualEndTime ?? this.actualEndTime,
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
        actualEndTime,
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
