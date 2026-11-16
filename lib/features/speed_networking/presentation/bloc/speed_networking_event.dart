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

  const RemoteVideoMutedChanged({
    required this.uid,
    required this.isMuted,
  });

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
