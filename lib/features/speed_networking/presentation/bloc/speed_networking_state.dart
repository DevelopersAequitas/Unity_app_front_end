import 'package:equatable/equatable.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/entities/speed_networking_match_entity.dart';

abstract class SpeedNetworkingState extends Equatable {
  const SpeedNetworkingState();
  @override
  List<Object?> get props => [];
}

class SpeedNetworkingInitial extends SpeedNetworkingState {
  const SpeedNetworkingInitial();
}

class SpeedNetworkingLoading extends SpeedNetworkingState {
  final String message;
  const SpeedNetworkingLoading({this.message = 'Connecting...'});
  @override
  List<Object?> get props => [message];
}

enum NextPeerRequiredReason {
  skipped,
  blocked,
  peerSkipped,
  suggestionExpired,
  peerDidNotRespond,
  noPeersAvailable,
}

class SpeedNetworkingWaitingRoom extends SpeedNetworkingState {
  final String eventId;
  final String title;
  final int activeAttendeesCount;
  final int peersInMeetingsCount;
  final int? availablePeersCount;
  final bool isLoadingCount;
  final bool isPaused;
  final String message;

  const SpeedNetworkingWaitingRoom({
    required this.eventId,
    required this.title,
    required this.activeAttendeesCount,
    this.peersInMeetingsCount = 0,
    this.availablePeersCount,
    this.isLoadingCount = false,
    this.isPaused = false,
    required this.message,
  });
  @override
  List<Object?> get props => [
        eventId,
        title,
        activeAttendeesCount,
        peersInMeetingsCount,
        availablePeersCount,
        isLoadingCount,
        isPaused,
        message,
      ];
}

class SpeedNetworkingSkipProcessing extends SpeedNetworkingState {
  final String eventId;
  final PeerProfileEntity peer;
  final String message;

  const SpeedNetworkingSkipProcessing({
    required this.eventId,
    required this.peer,
    this.message = 'Skipping peer...',
  });

  @override
  List<Object?> get props => [eventId, peer, message];
}

class SpeedNetworkingBlockProcessing extends SpeedNetworkingState {
  final String eventId;
  final PeerProfileEntity peer;
  final String message;

  const SpeedNetworkingBlockProcessing({
    required this.eventId,
    required this.peer,
    this.message = 'Blocking peer...',
  });

  @override
  List<Object?> get props => [eventId, peer, message];
}

class SpeedNetworkingNextPeerRequired extends SpeedNetworkingState {
  final String eventId;
  final NextPeerRequiredReason reason;
  final String? previousPeerName;
  final bool noPeersAvailable;
  final String? errorMessage;
  final bool isSearching;

  const SpeedNetworkingNextPeerRequired({
    required this.eventId,
    required this.reason,
    this.previousPeerName,
    this.noPeersAvailable = false,
    this.errorMessage,
    this.isSearching = false,
  });

  SpeedNetworkingNextPeerRequired copyWith({
    String? eventId,
    NextPeerRequiredReason? reason,
    String? previousPeerName,
    bool? noPeersAvailable,
    String? errorMessage,
    bool clearError = false,
    bool? isSearching,
  }) {
    return SpeedNetworkingNextPeerRequired(
      eventId: eventId ?? this.eventId,
      reason: reason ?? this.reason,
      previousPeerName: previousPeerName ?? this.previousPeerName,
      noPeersAvailable: noPeersAvailable ?? this.noPeersAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSearching: isSearching ?? this.isSearching,
    );
  }

  @override
  List<Object?> get props => [
        eventId,
        reason,
        previousPeerName,
        noPeersAvailable,
        errorMessage,
        isSearching,
      ];
}

class SpeedNetworkingMeetingLeft extends SpeedNetworkingState {
  final String eventId;

  const SpeedNetworkingMeetingLeft({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class SpeedNetworkingPaymentRequired extends SpeedNetworkingState {
  final String eventId;
  final Map<String, dynamic> razorpayPayload;
  final String message;

  const SpeedNetworkingPaymentRequired({
    required this.eventId,
    required this.razorpayPayload,
    required this.message,
  });
  @override
  List<Object?> get props => [eventId, razorpayPayload, message];
}

class SpeedNetworkingAccessRestricted extends SpeedNetworkingState {
  final String eventId;
  final String message;
  final bool isCircleRestricted;

  const SpeedNetworkingAccessRestricted({
    required this.eventId,
    required this.message,
    this.isCircleRestricted = false,
  });
  @override
  List<Object?> get props => [eventId, message, isCircleRestricted];
}

class SpeedNetworkingMatchPreview extends SpeedNetworkingState {
  final String eventId;
  final SpeedNetworkingMatchEntity match;
  final PeerProfileEntity peer;
  final int secondsRemaining;
  final bool isAcceptedByMe;
  final bool peerAccepted;
  final bool isConnecting;

  const SpeedNetworkingMatchPreview({
    required this.eventId,
    required this.match,
    required this.peer,
    required this.secondsRemaining,
    this.isAcceptedByMe = false,
    this.peerAccepted = false,
    this.isConnecting = false,
  });

  SpeedNetworkingMatchPreview copyWith({
    String? eventId,
    SpeedNetworkingMatchEntity? match,
    PeerProfileEntity? peer,
    int? secondsRemaining,
    bool? isAcceptedByMe,
    bool? peerAccepted,
    bool? isConnecting,
  }) {
    return SpeedNetworkingMatchPreview(
      eventId: eventId ?? this.eventId,
      match: match ?? this.match,
      peer: peer ?? this.peer,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isAcceptedByMe: isAcceptedByMe ?? this.isAcceptedByMe,
      peerAccepted: peerAccepted ?? this.peerAccepted,
      isConnecting: isConnecting ?? this.isConnecting,
    );
  }

  @override
  List<Object?> get props => [
        eventId,
        match,
        peer,
        secondsRemaining,
        isAcceptedByMe,
        peerAccepted,
        isConnecting,
      ];
}

class SpeedNetworkingInCall extends SpeedNetworkingState {
  final String eventId;
  final SpeedNetworkingMatchEntity match;
  final int secondsRemaining;
  final bool isMicMuted;
  final bool isVideoDisabled;
  final bool isFrontCamera;
  final int? remoteUid;
  final bool isRemoteVideoMuted;
  final bool isRemoteAudioMuted;
  final bool isLeavingOrAdvancing;
  final DateTime? callExpiresAt;
  final bool canExtend;
  final int extendCooldownSeconds;
  final bool isExtending;
  final int currentRound;

  const SpeedNetworkingInCall({
    required this.eventId,
    required this.match,
    required this.secondsRemaining,
    this.isMicMuted = false,
    this.isVideoDisabled = false,
    this.isFrontCamera = true,
    this.remoteUid,
    this.isRemoteVideoMuted = false,
    this.isRemoteAudioMuted = false,
    this.isLeavingOrAdvancing = false,
    this.callExpiresAt,
    this.canExtend = true,
    this.extendCooldownSeconds = 0,
    this.isExtending = false,
    this.currentRound = 1,
  });

  SpeedNetworkingInCall copyWith({
    String? eventId,
    SpeedNetworkingMatchEntity? match,
    int? secondsRemaining,
    bool? isMicMuted,
    bool? isVideoDisabled,
    bool? isFrontCamera,
    int? remoteUid,
    bool? isRemoteVideoMuted,
    bool? isRemoteAudioMuted,
    bool? isLeavingOrAdvancing,
    DateTime? callExpiresAt,
    bool? canExtend,
    int? extendCooldownSeconds,
    bool? isExtending,
    int? currentRound,
    bool clearRemoteUid = false,
  }) {
    return SpeedNetworkingInCall(
      eventId: eventId ?? this.eventId,
      match: match ?? this.match,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isMicMuted: isMicMuted ?? this.isMicMuted,
      isVideoDisabled: isVideoDisabled ?? this.isVideoDisabled,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      remoteUid: clearRemoteUid ? null : (remoteUid ?? this.remoteUid),
      isRemoteVideoMuted: isRemoteVideoMuted ?? this.isRemoteVideoMuted,
      isRemoteAudioMuted: isRemoteAudioMuted ?? this.isRemoteAudioMuted,
      isLeavingOrAdvancing: isLeavingOrAdvancing ?? this.isLeavingOrAdvancing,
      callExpiresAt: callExpiresAt ?? this.callExpiresAt,
      canExtend: canExtend ?? this.canExtend,
      extendCooldownSeconds:
          extendCooldownSeconds ?? this.extendCooldownSeconds,
      isExtending: isExtending ?? this.isExtending,
      currentRound: currentRound ?? this.currentRound,
    );
  }

  @override
  List<Object?> get props => [
        eventId,
        match,
        secondsRemaining,
        isMicMuted,
        isVideoDisabled,
        isFrontCamera,
        remoteUid,
        isRemoteVideoMuted,
        isRemoteAudioMuted,
        isLeavingOrAdvancing,
        callExpiresAt,
        canExtend,
        extendCooldownSeconds,
        isExtending,
        currentRound,
      ];
}

class SpeedNetworkingRoundFinished extends SpeedNetworkingState {
  final String eventId;
  final PeerProfileEntity? lastMetPeer;
  final int currentRound;
  final int totalRounds;
  final List<PeerProfileEntity> interactedPeers;

  const SpeedNetworkingRoundFinished({
    required this.eventId,
    this.lastMetPeer,
    required this.currentRound,
    required this.totalRounds,
    this.interactedPeers = const [],
  });

  @override
  List<Object?> get props => [
        eventId,
        lastMetPeer,
        currentRound,
        totalRounds,
        interactedPeers,
      ];
}

class SpeedNetworkingOnBreak extends SpeedNetworkingState {
  final String eventId;
  final int secondsRemaining;
  final int totalDurationSeconds;
  final PeerProfileEntity? incomingPeer;
  final SpeedNetworkingMatchEntity? incomingMatch;

  const SpeedNetworkingOnBreak({
    required this.eventId,
    required this.secondsRemaining,
    required this.totalDurationSeconds,
    this.incomingPeer,
    this.incomingMatch,
  });

  SpeedNetworkingOnBreak copyWith({
    String? eventId,
    int? secondsRemaining,
    int? totalDurationSeconds,
    PeerProfileEntity? incomingPeer,
    SpeedNetworkingMatchEntity? incomingMatch,
    bool clearIncoming = false,
  }) {
    return SpeedNetworkingOnBreak(
      eventId: eventId ?? this.eventId,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
      incomingPeer: clearIncoming ? null : (incomingPeer ?? this.incomingPeer),
      incomingMatch: clearIncoming ? null : (incomingMatch ?? this.incomingMatch),
    );
  }

  @override
  List<Object?> get props => [
        eventId,
        secondsRemaining,
        totalDurationSeconds,
        incomingPeer,
        incomingMatch,
      ];
}

class SpeedNetworkingCompleted extends SpeedNetworkingState {
  final String eventId;
  final String message;
  final int roundsCompleted;
  final List<PeerProfileEntity> interactedPeers;
  final int? qualifyingPeersCount;
  final int? lifeImpactEarned;
  final int? coinsEarned;
  final int? peersMetCount;
  final bool isLoadingSummary;
  final String? summaryError;

  const SpeedNetworkingCompleted({
    required this.eventId,
    required this.message,
    required this.roundsCompleted,
    this.interactedPeers = const [],
    this.qualifyingPeersCount,
    this.lifeImpactEarned,
    this.coinsEarned,
    this.peersMetCount,
    this.isLoadingSummary = false,
    this.summaryError,
  });
  @override
  List<Object?> get props => [
        eventId,
        message,
        roundsCompleted,
        interactedPeers,
        qualifyingPeersCount,
        lifeImpactEarned,
        coinsEarned,
        peersMetCount,
        isLoadingSummary,
        summaryError,
      ];
}

class SpeedNetworkingError extends SpeedNetworkingState {
  final String message;
  final String eventId;

  const SpeedNetworkingError({required this.message, required this.eventId});
  @override
  List<Object?> get props => [message, eventId];
}
