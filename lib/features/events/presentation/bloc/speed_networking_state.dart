import 'package:equatable/equatable.dart';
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

  const SpeedNetworkingLoading({this.message = 'Connecting to speed networking...'});

  @override
  List<Object?> get props => [message];
}

class SpeedNetworkingSuccess extends SpeedNetworkingState {
  final SpeedNetworkingMatchEntity match;
  final bool isSwitchingPeer;

  const SpeedNetworkingSuccess({
    required this.match,
    this.isSwitchingPeer = false,
  });

  SpeedNetworkingSuccess copyWith({
    SpeedNetworkingMatchEntity? match,
    bool? isSwitchingPeer,
  }) {
    return SpeedNetworkingSuccess(
      match: match ?? this.match,
      isSwitchingPeer: isSwitchingPeer ?? this.isSwitchingPeer,
    );
  }

  @override
  List<Object?> get props => [match, isSwitchingPeer];
}

class SpeedNetworkingError extends SpeedNetworkingState {
  final String message;

  const SpeedNetworkingError(this.message);

  @override
  List<Object?> get props => [message];
}
