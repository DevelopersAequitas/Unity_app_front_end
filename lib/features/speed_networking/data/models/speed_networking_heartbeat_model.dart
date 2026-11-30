import 'peer_profile_model.dart';
import 'speed_networking_match_model.dart';

class SpeedNetworkingHeartbeatModel {
  final int activeAttendeesCount;
  final int? peersInMeetingsCount;
  final int? availablePeersCount;
  final DateTime? serverTime;
  final bool hasActiveMatch;
  final bool isPaused;
  final String lastHeartbeatAt;
  final SpeedNetworkingMatchModel? match;
  final PeerProfileModel? incomingMatchPeer;

  const SpeedNetworkingHeartbeatModel({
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

  factory SpeedNetworkingHeartbeatModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final count =
        _parseInt(data['active_attendees_count']) ??
        _parseInt(json['active_attendees_count']) ??
        0;
    final peersInMeetings =
        _parseInt(data['peers_in_meetings_count']) ??
        _parseInt(data['in_call_count']) ??
        _parseInt(data['active_meeting_participants_count']) ??
        _parseInt(data['participants_in_meetings_count']) ??
        _parseInt(json['peers_in_meetings_count']) ??
        _parseInt(json['in_call_count']);
    final availablePeers =
        _parseInt(data['available_peers_count']) ??
        _parseInt(data['waiting_peers_count']) ??
        _parseInt(data['searching_peers_count']) ??
        _parseInt(json['available_peers_count']) ??
        _parseInt(json['waiting_peers_count']);
    final serverTime = _parseDateTime(
      data['server_time'] ??
          json['server_time'] ??
          data['last_heartbeat_at'] ??
          json['last_heartbeat_at'],
    );

    final hasMatchFields =
        (data['channel_id'] != null &&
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
                                      ? json['active_match']
                                            as Map<String, dynamic>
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

    final hasMatch =
        data['has_active_match'] == true ||
        data['has_active_match'] == 1 ||
        json['has_active_match'] == true ||
        (matchModel != null &&
            matchModel.channelId.isNotEmpty &&
            !matchModel.isWaiting &&
            !matchModel.isBreakRound &&
            !matchModel.completed);

    final lastHeartbeat =
        data['last_heartbeat_at']?.toString() ??
        DateTime.now().toIso8601String();
    final isPaused = data['is_paused'] == true || json['is_paused'] == true;

    return SpeedNetworkingHeartbeatModel(
      activeAttendeesCount: count,
      peersInMeetingsCount: peersInMeetings,
      availablePeersCount: availablePeers,
      serverTime: serverTime,
      hasActiveMatch: hasMatch,
      isPaused: isPaused,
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

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    var s = value.toString().trim();
    if (s.isEmpty) return null;
    if (!s.endsWith('Z') &&
        !s.contains('+') &&
        !RegExp(r'T?\d{2}:\d{2}:\d{2}-\d{2}').hasMatch(s)) {
      s = '${s.replaceAll(' ', 'T')}Z';
    }
    return DateTime.tryParse(s)?.toUtc();
  }

  Map<String, dynamic> toJson() {
    return {
      'active_attendees_count': activeAttendeesCount,
      if (peersInMeetingsCount != null)
        'peers_in_meetings_count': peersInMeetingsCount,
      if (availablePeersCount != null)
        'available_peers_count': availablePeersCount,
      if (serverTime != null) 'server_time': serverTime!.toIso8601String(),
      'has_active_match': hasActiveMatch,
      'last_heartbeat_at': lastHeartbeatAt,
      'match': match?.toJson(),
    };
  }
}
