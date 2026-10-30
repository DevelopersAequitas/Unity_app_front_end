import 'package:equatable/equatable.dart';

abstract class SpeedNetworkingLobbyEvent extends Equatable {
  const SpeedNetworkingLobbyEvent();

  @override
  List<Object?> get props => [];
}

class FetchActiveSpeedNetworkingEvent extends SpeedNetworkingLobbyEvent {
  const FetchActiveSpeedNetworkingEvent();
}

class FetchSpeedNetworkingEventDetails extends SpeedNetworkingLobbyEvent {
  final String eventId;
  const FetchSpeedNetworkingEventDetails(this.eventId);

  @override
  List<Object?> get props => [eventId];
}
