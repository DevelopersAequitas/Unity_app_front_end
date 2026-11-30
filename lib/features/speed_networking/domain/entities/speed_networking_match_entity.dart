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
  final int extendCount;
  final int maxExtendLimit;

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
    this.extendCount = 0,
    this.maxExtendLimit = 5,
  });

  SpeedNetworkingMatchEntity copyWith({
    String? eventId,
    String? title,
    int? currentRound,
    int? totalRounds,
    int? roundDurationSeconds,
    int? breakDurationSeconds,
    int? remainingSeconds,
    String? channelId,
    String? agoraToken,
    String? agoraAppId,
    bool? isBreakRound,
    bool? isWaiting,
    bool? hasMetAllPeers,
    bool? completed,
    String? message,
    PeerProfileEntity? peer,
    String? status,
    bool? requiresPayment,
    bool? canJoin,
    bool? circleRestricted,
    String? registrationId,
    Map<String, dynamic>? razorpayPayload,
    List<PeerProfileEntity>? interactedPeers,
    String? matchId,
    String? matchStatus,
    String? myDecision,
    String? peerDecision,
    bool? bothAccepted,
    int? previewDurationSeconds,
    DateTime? callStartedAt,
    DateTime? callExpiresAt,
    DateTime? previewExpiresAt,
    DateTime? serverTime,
    bool? isRecycledSkip,
    int? skipCount,
    int? maxSkipLimit,
    String? nextStep,
    bool? isPaused,
    bool? canExtend,
    bool? extensionUsed,
    int? extendCount,
    int? maxExtendLimit,
  }) {
    return SpeedNetworkingMatchEntity(
      eventId: eventId ?? this.eventId,
      title: title ?? this.title,
      currentRound: currentRound ?? this.currentRound,
      totalRounds: totalRounds ?? this.totalRounds,
      roundDurationSeconds:
          roundDurationSeconds ?? this.roundDurationSeconds,
      breakDurationSeconds:
          breakDurationSeconds ?? this.breakDurationSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      channelId: channelId ?? this.channelId,
      agoraToken: agoraToken ?? this.agoraToken,
      agoraAppId: agoraAppId ?? this.agoraAppId,
      isBreakRound: isBreakRound ?? this.isBreakRound,
      isWaiting: isWaiting ?? this.isWaiting,
      hasMetAllPeers: hasMetAllPeers ?? this.hasMetAllPeers,
      completed: completed ?? this.completed,
      message: message ?? this.message,
      peer: peer ?? this.peer,
      status: status ?? this.status,
      requiresPayment: requiresPayment ?? this.requiresPayment,
      canJoin: canJoin ?? this.canJoin,
      circleRestricted: circleRestricted ?? this.circleRestricted,
      registrationId: registrationId ?? this.registrationId,
      razorpayPayload: razorpayPayload ?? this.razorpayPayload,
      interactedPeers: interactedPeers ?? this.interactedPeers,
      matchId: matchId ?? this.matchId,
      matchStatus: matchStatus ?? this.matchStatus,
      myDecision: myDecision ?? this.myDecision,
      peerDecision: peerDecision ?? this.peerDecision,
      bothAccepted: bothAccepted ?? this.bothAccepted,
      previewDurationSeconds:
          previewDurationSeconds ?? this.previewDurationSeconds,
      callStartedAt: callStartedAt ?? this.callStartedAt,
      callExpiresAt: callExpiresAt ?? this.callExpiresAt,
      previewExpiresAt: previewExpiresAt ?? this.previewExpiresAt,
      serverTime: serverTime ?? this.serverTime,
      isRecycledSkip: isRecycledSkip ?? this.isRecycledSkip,
      skipCount: skipCount ?? this.skipCount,
      maxSkipLimit: maxSkipLimit ?? this.maxSkipLimit,
      nextStep: nextStep ?? this.nextStep,
      isPaused: isPaused ?? this.isPaused,
      canExtend: canExtend ?? this.canExtend,
      extensionUsed: extensionUsed ?? this.extensionUsed,
      extendCount: extendCount ?? this.extendCount,
      maxExtendLimit: maxExtendLimit ?? this.maxExtendLimit,
    );
  }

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
        extendCount,
        maxExtendLimit,
      ];
}
