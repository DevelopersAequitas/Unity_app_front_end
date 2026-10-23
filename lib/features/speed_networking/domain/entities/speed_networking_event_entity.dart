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
  final int participantsCount;
  final bool isRegistered;
  final double ticketPrice;
  final String amount;
  final String currency;
  final bool isPaid;
  final bool paymentRequired;
  final String paymentStatus;
  final String? circleId;
  final String? circleName;
  final bool circleRestricted;
  final bool canJoin;
  final String? registrationId;
  final Map<String, dynamic>? razorpayPayload;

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
    required this.participantsCount,
    required this.isRegistered,
    this.ticketPrice = 0.0,
    this.amount = '0.00',
    this.currency = 'INR',
    this.isPaid = false,
    this.paymentRequired = false,
    this.paymentStatus = 'free',
    this.circleId,
    this.circleName,
    this.circleRestricted = false,
    this.canJoin = true,
    this.registrationId,
    this.razorpayPayload,
  });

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
        participantsCount,
        isRegistered,
        ticketPrice,
        amount,
        currency,
        isPaid,
        paymentRequired,
        paymentStatus,
        circleId,
        circleName,
        circleRestricted,
        canJoin,
        registrationId,
        razorpayPayload,
      ];
}
