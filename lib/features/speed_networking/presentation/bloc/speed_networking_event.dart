import 'package:equatable/equatable.dart';
import '../../domain/entities/peer_profile_entity.dart';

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

/// Dispatched when the user taps "Next Peer" during an active call (Scenario A:
/// advance directly to the next peer without showing the Find Next Peer CTA screen).
class NextPeerDuringCallRequested extends SpeedNetworkingEvent {
  const NextPeerDuringCallRequested();
}

class ExtendCallRequested extends SpeedNetworkingEvent {
  const ExtendCallRequested();
}

class LeaveSpeedNetworkingSession extends SpeedNetworkingEvent {
  final bool showSummary;

  const LeaveSpeedNetworkingSession({this.showSummary = false});

  @override
  List<Object?> get props => [showSummary];
}

class RetrySummaryRequested extends SpeedNetworkingEvent {
  const RetrySummaryRequested();
}

class AppLifecycleResumed extends SpeedNetworkingEvent {
  const AppLifecycleResumed();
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

class RemoteAudioMutedChanged extends SpeedNetworkingEvent {
  final int uid;
  final bool isMuted;

  const RemoteAudioMutedChanged({required this.uid, required this.isMuted});

  @override
  List<Object?> get props => [uid, isMuted];
}

class RoundEnded extends SpeedNetworkingEvent {
  final bool expiredNaturally;

  const RoundEnded({this.expiredNaturally = false});

  @override
  List<Object?> get props => [expiredNaturally];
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

/// Dispatched when the user taps Connect on the matched peer preview
class AcceptMatchedPeer extends SpeedNetworkingEvent {
  const AcceptMatchedPeer();
}

/// Dispatched when the user taps Skip on the matched peer preview
class DeclineMatchedPeer extends SpeedNetworkingEvent {
  const DeclineMatchedPeer();
}

/// Dispatched every second during the match preview countdown
class MatchPreviewTimerTicked extends SpeedNetworkingEvent {
  const MatchPreviewTimerTicked();
}

/// Dispatched when the user blocks a peer from Speed Networking matching
class BlockAndSkipPeer extends SpeedNetworkingEvent {
  final PeerProfileEntity peer;
  final String reason;

  const BlockAndSkipPeer({
    required this.peer,
    this.reason = 'Blocked during Speed Collaboration',
  });

  @override
  List<Object?> get props => [peer, reason];
}

/// Dispatched when the user unblocks a peer from Speed Networking matching
class UnblockPeerFromMatching extends SpeedNetworkingEvent {
  final String peerId;

  const UnblockPeerFromMatching(this.peerId);

  @override
  List<Object?> get props => [peerId];
}

/// Refreshes the active blocked-peer list inside SpeedNetworkingBloc
class SyncBlockedPeers extends SpeedNetworkingEvent {
  const SyncBlockedPeers();
}
