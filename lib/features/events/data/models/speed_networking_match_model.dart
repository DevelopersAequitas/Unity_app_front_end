class SpeedNetworkingPeerInfo {
  final String id;
  final String name;
  final String? designation;
  final String? company;
  final String? avatarUrl;
  final String? city;
  final String? bio;
  final String? industry;
  final List<String> skills;
  final String? connectionStatus;

  const SpeedNetworkingPeerInfo({
    required this.id,
    required this.name,
    this.designation,
    this.company,
    this.avatarUrl,
    this.city,
    this.bio,
    this.industry,
    this.skills = const [],
    this.connectionStatus,
  });

  factory SpeedNetworkingPeerInfo.fromJson(Map<String, dynamic> json) {
    return SpeedNetworkingPeerInfo(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Peer Member',
      designation: json['designation']?.toString(),
      company: json['company']?.toString(),
      avatarUrl: json['avatar_url']?.toString() ?? json['profile_pic']?.toString(),
      city: json['city']?.toString(),
      bio: json['bio']?.toString() ?? json['about']?.toString(),
      industry: json['industry']?.toString() ?? json['category']?.toString(),
      skills: (json['skills'] is List)
          ? (json['skills'] as List).map((e) => e.toString()).toList()
          : const [],
      connectionStatus: json['connection_status']?.toString(),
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
  final bool hasMetAllPeers;
  final String? message;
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
    this.hasMetAllPeers = false,
    this.message,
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
      hasMetAllPeers: (matchMap['has_met_all_peers'] ?? matchMap['all_peers_met'] ?? json['has_met_all_peers']) as bool? ?? false,
      message: (matchMap['message'] ?? json['message'])?.toString(),
      remainingSeconds: (matchMap['remaining_seconds'] ?? json['remaining_seconds']) as int?,
      peer: matchMap['peer'] is Map
          ? SpeedNetworkingPeerInfo.fromJson(matchMap['peer'] as Map<String, dynamic>)
          : null,
    );
  }
}
