import 'package:equatable/equatable.dart';

abstract class SpeedNetworkingEvent extends Equatable {
  const SpeedNetworkingEvent();

  @override
  List<Object?> get props => [];
}

class JoinSpeedNetworkingSession extends SpeedNetworkingEvent {
  final String eventId;

  const JoinSpeedNetworkingSession(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

class VerifyPaymentAndJoin extends SpeedNetworkingEvent {
  final String eventId;
  final String orderId;
  final String paymentId;
  final String signature;

  const VerifyPaymentAndJoin({
    required this.eventId,
    required this.orderId,
    required this.paymentId,
    required this.signature,
  });

  @override
  List<Object?> get props => [eventId, orderId, paymentId, signature];
}

class HeartbeatTriggered extends SpeedNetworkingEvent {
  const HeartbeatTriggered();
}

class CallTimerTicked extends SpeedNetworkingEvent {
  const CallTimerTicked();
}

class NextMatchRequested extends SpeedNetworkingEvent {
  const NextMatchRequested();
}

class LeaveSpeedNetworkingSession extends SpeedNetworkingEvent {
  const LeaveSpeedNetworkingSession();
}

class ToggleMicrophone extends SpeedNetworkingEvent {
  const ToggleMicrophone();
}

class ToggleVideoCamera extends SpeedNetworkingEvent {
  const ToggleVideoCamera();
}

class SwitchCameraDevice extends SpeedNetworkingEvent {
  const SwitchCameraDevice();
}

class RemoteUserJoined extends SpeedNetworkingEvent {
  final int uid;

  const RemoteUserJoined(this.uid);

  @override
  List<Object?> get props => [uid];
}

class RemoteUserLeft extends SpeedNetworkingEvent {
  final int uid;

  const RemoteUserLeft(this.uid);

  @override
  List<Object?> get props => [uid];
}

class InCallSyncTriggered extends SpeedNetworkingEvent {
  const InCallSyncTriggered();
}

class RemoteVideoMutedChanged extends SpeedNetworkingEvent {
  final int uid;
  final bool isMuted;

  const RemoteVideoMutedChanged({required this.uid, required this.isMuted});

  @override
  List<Object?> get props => [uid, isMuted];
}

class RoundEnded extends SpeedNetworkingEvent {
  const RoundEnded();
}

class StartBreak extends SpeedNetworkingEvent {
  final int durationMinutes;

  const StartBreak({this.durationMinutes = 5});

  @override
  List<Object?> get props => [durationMinutes];
}

class BreakTimerTicked extends SpeedNetworkingEvent {
  const BreakTimerTicked();
}

class EndBreakEarly extends SpeedNetworkingEvent {
  const EndBreakEarly();
}

class AcceptIncomingMatch extends SpeedNetworkingEvent {
  const AcceptIncomingMatch();
}

class DeclineIncomingMatch extends SpeedNetworkingEvent {
  const DeclineIncomingMatch();
}

/// Dispatched when the user approves connecting to the previewed peer
class AcceptMatchedPeer extends SpeedNetworkingEvent {
  const AcceptMatchedPeer();
}

/// Dispatched when the user skips or declines connecting to the previewed peer
class DeclineMatchedPeer extends SpeedNetworkingEvent {
  const DeclineMatchedPeer();
}

/// Dispatched when the 15-second decision countdown ticks for match preview
class MatchPreviewTimerTicked extends SpeedNetworkingEvent {
  const MatchPreviewTimerTicked();
}

/// Dispatched when the user blocks a peer during match preview or live call
class BlockAndSkipPeer extends SpeedNetworkingEvent {
  final String peerId;
  final String peerName;
  final String? peerAvatar;
  final String reason;

  const BlockAndSkipPeer({
    required this.peerId,
    this.peerName = 'Peer',
    this.peerAvatar,
    this.reason = 'Blocked during Speed Networking',
  });

  @override
  List<Object?> get props => [peerId, peerName, peerAvatar, reason];
}

/// Dispatched when the user unblocks a peer from matching
class UnblockPeerFromMatching extends SpeedNetworkingEvent {
  final String peerId;

  const UnblockPeerFromMatching(this.peerId);

  @override
  List<Object?> get props => [peerId];
}
