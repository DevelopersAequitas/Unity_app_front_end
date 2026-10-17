class SpeedNetworkingPeerInfo {
  final String id;
  final String name;
  final String? designation;
  final String? company;
  final String? avatarUrl;
  final String? city;

  const SpeedNetworkingPeerInfo({
    required this.id,
    required this.name,
    this.designation,
    this.company,
    this.avatarUrl,
    this.city,
  });

  factory SpeedNetworkingPeerInfo.fromJson(Map<String, dynamic> json) {
    return SpeedNetworkingPeerInfo(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Peer Member',
      designation: json['designation']?.toString(),
      company: json['company']?.toString(),
      avatarUrl: json['avatar_url']?.toString() ?? json['profile_pic']?.toString(),
      city: json['city']?.toString(),
    );
  }
}

class SpeedNetworkingMatchModel {
  final String eventId;
  final String eventTitle;
  final int roundDurationSeconds;
  final int currentRound;
  final int totalRounds;
  final String channelId;
  final String token;
  final String? agoraAppId;
  final bool isBreakRound;
  final SpeedNetworkingPeerInfo? peer;
  final int? remainingSeconds;

  const SpeedNetworkingMatchModel({
    required this.eventId,
    required this.eventTitle,
    required this.roundDurationSeconds,
    required this.currentRound,
    required this.totalRounds,
    required this.channelId,
    required this.token,
    this.agoraAppId,
    this.isBreakRound = false,
    this.peer,
    this.remainingSeconds,
  });

  factory SpeedNetworkingMatchModel.fromJson(Map<String, dynamic> json) {
    final eventMap = json['event'] is Map ? json['event'] as Map<String, dynamic> : json;
    final matchMap = json['match'] is Map ? json['match'] as Map<String, dynamic> : json;

    return SpeedNetworkingMatchModel(
      eventId: (matchMap['event_id'] ?? eventMap['id'])?.toString() ?? '',
      eventTitle: (eventMap['title'] ?? eventMap['name'])?.toString() ?? 'Speed Networking',
      roundDurationSeconds: (matchMap['round_duration_seconds'] ?? eventMap['round_duration_seconds']) as int? ?? 300,
      currentRound: (matchMap['current_round'] ?? json['round']) as int? ?? 1,
      totalRounds: (matchMap['total_rounds'] ?? eventMap['total_rounds']) as int? ?? 5,
      channelId: matchMap['channel_id']?.toString() ?? '',
      token: matchMap['agora_token']?.toString() ?? json['token']?.toString() ?? '',
      agoraAppId: json['agora_app_id']?.toString(),
      isBreakRound: matchMap['is_break_round'] as bool? ?? false,
      remainingSeconds: (matchMap['remaining_seconds'] ?? json['remaining_seconds']) as int?,
      peer: matchMap['peer'] is Map
          ? SpeedNetworkingPeerInfo.fromJson(matchMap['peer'] as Map<String, dynamic>)
          : null,
    );
  }
}
