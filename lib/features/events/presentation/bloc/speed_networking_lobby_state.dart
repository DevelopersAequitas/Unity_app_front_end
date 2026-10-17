import 'package:equatable/equatable.dart';
import '../../domain/entities/speed_networking_event_details_entity.dart';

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
  final SpeedNetworkingEventDetailsEntity event;

  const SpeedNetworkingLobbyLoaded(this.event);

  @override
  List<Object?> get props => [event];
}

class SpeedNetworkingLobbyEmpty extends SpeedNetworkingLobbyState {
  final String message;

  const SpeedNetworkingLobbyEmpty({
    this.message = 'No Speed Networking session is active or scheduled right now.',
  });

  @override
  List<Object?> get props => [message];
}

class SpeedNetworkingLobbyError extends SpeedNetworkingLobbyState {
  final String message;

  const SpeedNetworkingLobbyError(this.message);

  @override
  List<Object?> get props => [message];
}
