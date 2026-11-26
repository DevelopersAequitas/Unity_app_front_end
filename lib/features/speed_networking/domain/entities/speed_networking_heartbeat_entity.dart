import 'package:equatable/equatable.dart';
import 'peer_profile_entity.dart';
import 'speed_networking_match_entity.dart';

class SpeedNetworkingHeartbeatEntity extends Equatable {
  final int activeAttendeesCount;
  final int? peersInMeetingsCount;
  final int? availablePeersCount;
  final DateTime? serverTime;
  final bool hasActiveMatch;
  final bool isPaused;
  final String lastHeartbeatAt;
  final SpeedNetworkingMatchEntity? match;
  final PeerProfileEntity? incomingMatchPeer;

  const SpeedNetworkingHeartbeatEntity({
    required this.activeAttendeesCount,
    this.peersInMeetingsCount,
    this.availablePeersCount,
    this.serverTime,
    required this.hasActiveMatch,
    this.isPaused = false,
    required this.lastHeartbeatAt,
    this.match,
    this.incomingMatchPeer,
  });

  bool get hasExactMeetingCount => peersInMeetingsCount != null;

  int get effectivePeersInMeetingsCount =>
      peersInMeetingsCount ?? activeAttendeesCount;

  @override
  List<Object?> get props => [
        activeAttendeesCount,
        peersInMeetingsCount,
        availablePeersCount,
        serverTime,
        hasActiveMatch,
        isPaused,
        lastHeartbeatAt,
        match,
        incomingMatchPeer,
      ];
}
