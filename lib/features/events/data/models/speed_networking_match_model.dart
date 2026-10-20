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
      id: json['id']?.toString() ?? json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['full_name']?.toString() ?? 'Peer Member',
      designation: json['designation']?.toString() ?? json['title']?.toString(),
      company: json['company']?.toString() ?? json['company_name']?.toString(),
      avatarUrl: json['avatar_url']?.toString() ??
          json['profile_pic']?.toString() ??
          json['avatar']?.toString() ??
          json['photo']?.toString(),
      city: json['city']?.toString() ?? json['location']?.toString(),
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
  final String eventStatus;
  final String roundPhase;
  final int activeAttendeesCount;
  final int breakDurationSeconds;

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
    this.eventStatus = 'in_progress',
    this.roundPhase = 'round',
    this.activeAttendeesCount = 0,
    this.breakDurationSeconds = 15,
  });

  factory SpeedNetworkingMatchModel.fromJson(Map<String, dynamic> json) {
    final eventMap = json['event'] is Map ? json['event'] as Map<String, dynamic> : json;
    final matchMap = json['match'] is Map ? json['match'] as Map<String, dynamic> : json;
    final rawPhase = (json['round_phase'] ?? matchMap['round_phase'])?.toString();
    final isBreak = (matchMap['is_break_round'] ?? json['is_break_round']) as bool? ?? false;
    final chId = (matchMap['channel_id'] ??
            json['channel_id'] ??
            matchMap['channel_name'] ??
            json['channel_name'] ??
            matchMap['agora_channel'] ??
            json['agora_channel'] ??
            matchMap['room_name'] ??
            json['room_name'] ??
            matchMap['room_id'] ??
            json['room_id'])
            ?.toString() ??
        '';

    String computedPhase = 'round';
    if (rawPhase != null && rawPhase.isNotEmpty) {
      computedPhase = rawPhase.toLowerCase();
    } else if (isBreak) {
      computedPhase = 'break';
    } else if (chId.isEmpty) {
      computedPhase = 'lobby';
    }

    final rawPeer = matchMap['peer'] ??
        json['peer'] ??
        matchMap['partner'] ??
        json['partner'] ??
        matchMap['matched_user'] ??
        json['matched_user'] ??
        matchMap['participant'] ??
        json['participant'];

    return SpeedNetworkingMatchModel(
      eventId: (matchMap['event_id'] ?? eventMap['id'] ?? json['event_id'])?.toString() ?? '',
      eventTitle: (eventMap['title'] ?? eventMap['name'] ?? json['title'])?.toString() ?? 'Speed Networking',
      roundDurationSeconds: (matchMap['round_duration_seconds'] ?? eventMap['round_duration_seconds'] ?? json['round_duration_seconds']) as int? ?? 300,
      currentRound: (matchMap['current_round'] ?? json['current_round'] ?? json['round']) as int? ?? 1,
      totalRounds: (matchMap['total_rounds'] ?? eventMap['total_rounds'] ?? json['total_rounds']) as int? ?? 5,
      channelId: chId,
      token: (matchMap['agora_token'] ??
              json['agora_token'] ??
              matchMap['token'] ??
              json['token'] ??
              matchMap['rtc_token'] ??
              json['rtc_token'])
              ?.toString() ??
          '',
      agoraAppId: (json['agora_app_id'] ?? matchMap['agora_app_id'])?.toString(),
      isBreakRound: isBreak,
      hasMetAllPeers: (matchMap['has_met_all_peers'] ?? matchMap['all_peers_met'] ?? json['has_met_all_peers']) as bool? ?? false,
      message: (matchMap['message'] ?? json['message'])?.toString(),
      remainingSeconds: (matchMap['remaining_seconds'] ?? json['remaining_seconds']) as int?,
      eventStatus: (json['event_status'] ?? matchMap['event_status'] ?? eventMap['status'])?.toString() ?? 'in_progress',
      roundPhase: computedPhase,
      activeAttendeesCount: (json['active_attendees_count'] ?? matchMap['active_attendees_count']) as int? ?? 0,
      breakDurationSeconds: (json['break_duration_seconds'] ?? matchMap['break_duration_seconds']) as int? ?? 15,
      peer: rawPeer is Map<String, dynamic> ? SpeedNetworkingPeerInfo.fromJson(rawPeer) : null,
    );
  }
}
