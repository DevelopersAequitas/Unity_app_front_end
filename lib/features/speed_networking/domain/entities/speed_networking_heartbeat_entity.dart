import 'package:equatable/equatable.dart';
import 'peer_profile_entity.dart';
import 'speed_networking_match_entity.dart';

class SpeedNetworkingHeartbeatEntity extends Equatable {
  final int activeAttendeesCount;
  final bool hasActiveMatch;
  final String lastHeartbeatAt;
  final SpeedNetworkingMatchEntity? match;
  final PeerProfileEntity? incomingMatchPeer;

  const SpeedNetworkingHeartbeatEntity({
    required this.activeAttendeesCount,
    required this.hasActiveMatch,
    required this.lastHeartbeatAt,
    this.match,
    this.incomingMatchPeer,
  });

  @override
  List<Object?> get props => [
        activeAttendeesCount,
        hasActiveMatch,
        lastHeartbeatAt,
        match,
        incomingMatchPeer,
      ];
}
