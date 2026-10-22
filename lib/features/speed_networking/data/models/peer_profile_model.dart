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
  });

  factory PeerProfileModel.fromJson(Map<String, dynamic> json) {
    return PeerProfileModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Peer',
      designation: json['designation']?.toString() ?? '',
      company: json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      avatarUrl: json['avatar_url']?.toString() ??
          json['profile_photo_image']?.toString() ??
          '',
      city: json['city']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      industry: json['industry']?.toString() ?? '',
      skills: json['skills'] != null
          ? List<String>.from(
              (json['skills'] as List).map((e) => e.toString()),
            )
          : const [],
      connectionStatus: json['connection_status']?.toString() ?? 'none',
    );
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
    };
  }
}
