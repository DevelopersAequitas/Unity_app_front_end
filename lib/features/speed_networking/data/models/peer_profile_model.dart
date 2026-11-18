class PeerProfileModel {
  final String id;
  final String name;
  final String designation;
  final String company;
  final String avatarUrl;
  final String city;
  final String bio;
  final String industry;
  final List<String> skills;
  final String connectionStatus;
  final int impactScore;

  final String? creativeUrl;
  final String? p2pMeetingId;
  final bool p2pLogged;
  final int round;
  final int interactionDurationSeconds;
  final String? meetingNotes;
  final bool isFollowing;

  PeerProfileModel({
    required this.id,
    required this.name,
    required this.designation,
    required this.company,
    required this.avatarUrl,
    required this.city,
    required this.bio,
    required this.industry,
    required this.skills,
    required this.connectionStatus,
    this.impactScore = 0,
    this.creativeUrl,
    this.p2pMeetingId,
    this.p2pLogged = false,
    this.round = 1,
    this.interactionDurationSeconds = 0,
    this.meetingNotes,
    this.isFollowing = false,
  });

  factory PeerProfileModel.fromJson(Map<String, dynamic> json) {
    final rawImpact = json['life_impacted_count'] ??
        json['total_life_impact'] ??
        json['impact_score'] ??
        json['life_impact_score'] ??
        json['life_impact'] ??
        json['impact'] ??
        json['impact_count'] ??
        json['impacts_count'];

    final rawDuration = _parseInt(json['interaction_duration_seconds']) ?? 0;
    final hasExplicitUnlogged =
        json.containsKey('p2p_logged') &&
        (json['p2p_logged'] == false ||
            json['p2p_logged'] == 0 ||
            json['p2p_logged'] == '0');

    return PeerProfileModel(
      id: (json['id'] ??
              json['peer_id'] ??
              json['user_id'] ??
              json['_id'] ??
              json['attendee_id'] ??
              '')
          .toString()
          .trim(),
      name: (json['name'] ??
              json['display_name'] ??
              json['full_name'] ??
              'Peer')
          .toString()
          .trim(),
      designation: json['designation']?.toString() ?? '',
      company: json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      avatarUrl: json['avatar_url']?.toString() ??
          json['profile_photo_url']?.toString() ??
          json['profile_photo_image']?.toString() ??
          '',
      city: json['city']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      industry: json['industry']?.toString() ??
          json['category']?.toString() ??
          '',
      skills: json['skills'] is List
          ? List<String>.from(
              (json['skills'] as List).map((e) => e.toString()),
            )
          : const [],
      connectionStatus: json['connection_status']?.toString() ?? 'none',
      impactScore: _parseInt(rawImpact) ?? 0,
      creativeUrl: json['creative_url']?.toString(),
      p2pMeetingId: json['p2p_meeting_id']?.toString(),
      p2pLogged: json['p2p_logged'] == true ||
          json['p2p_logged'] == 1 ||
          json['p2p_logged'] == '1',
      round: _parseInt(json['round']) ?? 1,
      interactionDurationSeconds:
          (rawDuration == 0 && hasExplicitUnlogged) ? 1 : rawDuration,
      meetingNotes: (json['meeting_notes'] ?? json['notes'] ?? json['remarks'])
          ?.toString(),
      isFollowing: json['is_following'] == true ||
          json['is_following'] == 1 ||
          json['is_following'] == '1' ||
          json['following'] == true ||
          json['following'] == 1,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'designation': designation,
      'company': company,
      'avatar_url': avatarUrl,
      'city': city,
      'bio': bio,
      'industry': industry,
      'skills': skills,
      'connection_status': connectionStatus,
      'life_impacted_count': impactScore,
      'creative_url': creativeUrl,
      'p2p_meeting_id': p2pMeetingId,
      'p2p_logged': p2pLogged,
      'round': round,
      'interaction_duration_seconds': interactionDurationSeconds,
      'meeting_notes': meetingNotes,
      'is_following': isFollowing,
    };
  }
}
