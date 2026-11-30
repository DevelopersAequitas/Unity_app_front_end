import 'package:equatable/equatable.dart';
import 'peer_profile_entity.dart';

class SpeedNetworkingMatchEntity extends Equatable {
  final String eventId;
  final String title;
  final int currentRound;
  final int totalRounds;
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int remainingSeconds;
  final String channelId;
  final String agoraToken;
  final String? agoraAppId;
  final bool isBreakRound;
  final bool isWaiting;
  final bool hasMetAllPeers;
  final bool completed;
  final String? message;
  final PeerProfileEntity? peer;
  final String status;
  final bool requiresPayment;
  final bool canJoin;
  final bool circleRestricted;
  final String? registrationId;
  final Map<String, dynamic>? razorpayPayload;
  final List<PeerProfileEntity> interactedPeers;
  final String? matchId;
  final String matchStatus;
  final String myDecision;
  final String peerDecision;
  final bool bothAccepted;
  final int previewDurationSeconds;
  final DateTime? callStartedAt;
  final DateTime? callExpiresAt;
  final DateTime? previewExpiresAt;
  final DateTime? serverTime;
  final bool isRecycledSkip;
  final int skipCount;
  final int maxSkipLimit;
  final String? nextStep;
  final bool isPaused;
  final bool canExtend;
  final bool extensionUsed;

  const SpeedNetworkingMatchEntity({
    required this.eventId,
    required this.title,
    required this.currentRound,
    required this.totalRounds,
    required this.roundDurationSeconds,
    required this.breakDurationSeconds,
    required this.remainingSeconds,
    required this.channelId,
    required this.agoraToken,
    this.agoraAppId,
    required this.isBreakRound,
    required this.isWaiting,
    required this.hasMetAllPeers,
    required this.completed,
    this.message,
    this.peer,
    this.status = 'success',
    this.requiresPayment = false,
    this.canJoin = true,
    this.circleRestricted = false,
    this.registrationId,
    this.razorpayPayload,
    this.interactedPeers = const [],
    this.matchId,
    this.matchStatus = 'preview',
    this.myDecision = 'pending',
    this.peerDecision = 'pending',
    this.bothAccepted = false,
    this.previewDurationSeconds = 15,
    this.callStartedAt,
    this.callExpiresAt,
    this.previewExpiresAt,
    this.serverTime,
    this.isRecycledSkip = false,
    this.skipCount = 0,
    this.maxSkipLimit = 2,
    this.nextStep,
    this.isPaused = false,
    this.canExtend = true,
    this.extensionUsed = false,
  });

  @override
  List<Object?> get props => [
        eventId,
        title,
        currentRound,
        totalRounds,
        roundDurationSeconds,
        breakDurationSeconds,
        remainingSeconds,
        channelId,
        agoraToken,
        agoraAppId,
        isBreakRound,
        isWaiting,
        hasMetAllPeers,
        completed,
        message,
        peer,
        status,
        requiresPayment,
        canJoin,
        circleRestricted,
        registrationId,
        razorpayPayload,
        interactedPeers,
        matchId,
        matchStatus,
        myDecision,
        peerDecision,
        bothAccepted,
        previewDurationSeconds,
        callStartedAt,
        callExpiresAt,
        previewExpiresAt,
        serverTime,
        isRecycledSkip,
        skipCount,
        maxSkipLimit,
        nextStep,
        isPaused,
        canExtend,
        extensionUsed,
      ];
}
