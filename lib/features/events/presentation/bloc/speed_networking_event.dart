import 'package:equatable/equatable.dart';

abstract class SpeedNetworkingEvent extends Equatable {
  const SpeedNetworkingEvent();

  @override
  List<Object?> get props => [];
}

class JoinSpeedNetworkingEvent extends SpeedNetworkingEvent {
  final String eventId;

  const JoinSpeedNetworkingEvent({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class PollSpeedNetworkingMatchEvent extends SpeedNetworkingEvent {
  final String eventId;

  const PollSpeedNetworkingMatchEvent({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class GetNextPeerSpeedNetworkingEvent extends SpeedNetworkingEvent {
  final String eventId;

  const GetNextPeerSpeedNetworkingEvent({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class LeaveSpeedNetworkingSessionEvent extends SpeedNetworkingEvent {
  final String eventId;

  const LeaveSpeedNetworkingSessionEvent({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class HeartbeatSpeedNetworkingEvent extends SpeedNetworkingEvent {
  final String eventId;

  const HeartbeatSpeedNetworkingEvent({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class TransitionToBreakSpeedNetworkingEvent extends SpeedNetworkingEvent {
  final int? breakSeconds;

  const TransitionToBreakSpeedNetworkingEvent({this.breakSeconds});

  @override
  List<Object?> get props => [breakSeconds];
}
