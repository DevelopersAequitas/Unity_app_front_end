import 'speed_networking_match_model.dart';

class SpeedNetworkingHeartbeatModel {
  final int activeAttendeesCount;
  final bool hasActiveMatch;
  final String lastHeartbeatAt;
  final SpeedNetworkingMatchModel? match;

  SpeedNetworkingHeartbeatModel({
    required this.activeAttendeesCount,
    required this.hasActiveMatch,
    required this.lastHeartbeatAt,
    this.match,
  });

  factory SpeedNetworkingHeartbeatModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final count = _parseInt(data['active_attendees_count']) ??
        _parseInt(json['active_attendees_count']) ??
        0;

    final hasMatch = data['has_active_match'] == true ||
        data['has_active_match'] == 1 ||
        data['match'] != null;

    final lastHeartbeat = data['last_heartbeat_at']?.toString() ??
        DateTime.now().toIso8601String();

    SpeedNetworkingMatchModel? matchModel;
    if (data['match'] != null && data['match'] is Map<String, dynamic>) {
      matchModel = SpeedNetworkingMatchModel.fromJson(
        data['match'] as Map<String, dynamic>,
      );
    }

    return SpeedNetworkingHeartbeatModel(
      activeAttendeesCount: count,
      hasActiveMatch: hasMatch,
      lastHeartbeatAt: lastHeartbeat,
      match: matchModel,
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
