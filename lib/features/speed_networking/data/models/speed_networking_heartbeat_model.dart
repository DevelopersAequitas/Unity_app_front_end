import 'peer_profile_model.dart';
import 'speed_networking_match_model.dart';

class SpeedNetworkingHeartbeatModel {
  final int activeAttendeesCount;
  final bool hasActiveMatch;
  final String lastHeartbeatAt;
  final SpeedNetworkingMatchModel? match;
  final PeerProfileModel? incomingMatchPeer;

  const SpeedNetworkingHeartbeatModel({
    required this.activeAttendeesCount,
    required this.hasActiveMatch,
    required this.lastHeartbeatAt,
    this.match,
    this.incomingMatchPeer,
  });

  factory SpeedNetworkingHeartbeatModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final count = _parseInt(data['active_attendees_count']) ??
        _parseInt(json['active_attendees_count']) ??
        0;

    final hasMatchFields = (data['channel_id'] != null &&
            data['channel_id'].toString().isNotEmpty) ||
        (data['channel'] != null && data['channel'].toString().isNotEmpty) ||
        data['completed'] != null ||
        data['has_met_all_peers'] != null ||
        data['is_break_round'] != null ||
        data['is_waiting'] != null ||
        data['current_round'] != null ||
        data['remaining_seconds'] != null;

    final rawMatch = data['match'] is Map<String, dynamic>
        ? data['match'] as Map<String, dynamic>
        : (data['current_match'] is Map<String, dynamic>
            ? data['current_match'] as Map<String, dynamic>
            : (data['active_match'] is Map<String, dynamic>
                ? data['active_match'] as Map<String, dynamic>
                : (json['match'] is Map<String, dynamic>
                    ? json['match'] as Map<String, dynamic>
                    : (json['current_match'] is Map<String, dynamic>
                        ? json['current_match'] as Map<String, dynamic>
                        : (json['active_match'] is Map<String, dynamic>
                            ? json['active_match'] as Map<String, dynamic>
                            : (hasMatchFields ? data : null))))));

    SpeedNetworkingMatchModel? matchModel;
    if (rawMatch != null) {
      matchModel = SpeedNetworkingMatchModel.fromJson(rawMatch);
    }

    final rawIncoming = data['incoming_match_request'] is Map<String, dynamic>
        ? data['incoming_match_request'] as Map<String, dynamic>
        : (data['incoming_peer'] is Map<String, dynamic>
            ? data['incoming_peer'] as Map<String, dynamic>
            : (json['incoming_match_request'] is Map<String, dynamic>
                ? json['incoming_match_request'] as Map<String, dynamic>
                : null));

    PeerProfileModel? incomingPeer;
    if (rawIncoming != null) {
      final peerMap = rawIncoming['peer'] is Map<String, dynamic>
          ? rawIncoming['peer'] as Map<String, dynamic>
          : rawIncoming;
      incomingPeer = PeerProfileModel.fromJson(peerMap);
    }

    final hasMatch = data['has_active_match'] == true ||
        data['has_active_match'] == 1 ||
        json['has_active_match'] == true ||
        (matchModel != null &&
            matchModel.channelId.isNotEmpty &&
            !matchModel.isWaiting &&
            !matchModel.isBreakRound &&
            !matchModel.completed);

    final lastHeartbeat = data['last_heartbeat_at']?.toString() ??
        DateTime.now().toIso8601String();

    return SpeedNetworkingHeartbeatModel(
      activeAttendeesCount: count,
      hasActiveMatch: hasMatch,
      lastHeartbeatAt: lastHeartbeat,
      match: matchModel,
      incomingMatchPeer: incomingPeer,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'active_attendees_count': activeAttendeesCount,
      'has_active_match': hasActiveMatch,
      'last_heartbeat_at': lastHeartbeatAt,
      'match': match?.toJson(),
    };
  }
}
