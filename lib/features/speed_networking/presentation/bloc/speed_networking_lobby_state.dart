import 'package:equatable/equatable.dart';
import '../../domain/entities/speed_networking_event_entity.dart';

abstract class SpeedNetworkingLobbyState extends Equatable {
  const SpeedNetworkingLobbyState();

  @override
  List<Object?> get props => [];
}

class SpeedNetworkingLobbyInitial extends SpeedNetworkingLobbyState {
  const SpeedNetworkingLobbyInitial();
}

class SpeedNetworkingLobbyLoading extends SpeedNetworkingLobbyState {
  const SpeedNetworkingLobbyLoading();
}

class SpeedNetworkingLobbyLoaded extends SpeedNetworkingLobbyState {
  final SpeedNetworkingEventEntity? event;

  const SpeedNetworkingLobbyLoaded(this.event);

  @override
  List<Object?> get props => [event];
}

class SpeedNetworkingLobbyError extends SpeedNetworkingLobbyState {
  final String message;

  const SpeedNetworkingLobbyError(this.message);

  @override
  List<Object?> get props => [message];
}
