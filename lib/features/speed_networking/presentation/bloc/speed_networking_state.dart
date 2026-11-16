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

class SpeedNetworkingWaitingRoom extends SpeedNetworkingState {
  final String eventId;
  final String title;
  final int activeAttendeesCount;
  final String message;

  const SpeedNetworkingWaitingRoom({
    required this.eventId,
    required this.title,
    required this.activeAttendeesCount,
    required this.message,
  });
  @override
  List<Object?> get props => [eventId, title, activeAttendeesCount, message];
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

  const SpeedNetworkingMatchPreview({
    required this.eventId,
    required this.match,
    required this.peer,
    required this.secondsRemaining,
    this.isAcceptedByMe = false,
    this.peerAccepted = false,
  });

  SpeedNetworkingMatchPreview copyWith({
    String? eventId,
    SpeedNetworkingMatchEntity? match,
    PeerProfileEntity? peer,
    int? secondsRemaining,
    bool? isAcceptedByMe,
    bool? peerAccepted,
  }) {
    return SpeedNetworkingMatchPreview(
      eventId: eventId ?? this.eventId,
      match: match ?? this.match,
      peer: peer ?? this.peer,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isAcceptedByMe: isAcceptedByMe ?? this.isAcceptedByMe,
      peerAccepted: peerAccepted ?? this.peerAccepted,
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

  const SpeedNetworkingInCall({
    required this.eventId,
    required this.match,
    required this.secondsRemaining,
    this.isMicMuted = false,
    this.isVideoDisabled = false,
    this.isFrontCamera = true,
    this.remoteUid,
    this.isRemoteVideoMuted = false,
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

  const SpeedNetworkingCompleted({
    required this.eventId,
    required this.message,
    required this.roundsCompleted,
    this.interactedPeers = const [],
  });
  @override
  List<Object?> get props => [
        eventId,
        message,
        roundsCompleted,
        interactedPeers,
      ];
}

class SpeedNetworkingError extends SpeedNetworkingState {
  final String message;
  final String eventId;

  const SpeedNetworkingError({required this.message, required this.eventId});
  @override
  List<Object?> get props => [message, eventId];
}
