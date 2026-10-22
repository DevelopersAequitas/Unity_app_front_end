import 'package:equatable/equatable.dart';
import 'speed_networking_match_entity.dart';

class SpeedNetworkingHeartbeatEntity extends Equatable {
  final int activeAttendeesCount;
  final bool hasActiveMatch;
  final String lastHeartbeatAt;
  final SpeedNetworkingMatchEntity? match;

  const SpeedNetworkingHeartbeatEntity({
    required this.activeAttendeesCount,
    required this.hasActiveMatch,
    required this.lastHeartbeatAt,
    this.match,
  });

  @override
  List<Object?> get props => [
        activeAttendeesCount,
        hasActiveMatch,
        lastHeartbeatAt,
        match,
      ];
}
