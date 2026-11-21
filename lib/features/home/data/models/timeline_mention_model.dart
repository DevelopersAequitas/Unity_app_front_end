import '../../domain/entities/timeline_mention_entity.dart';

class TimelineMentionModel {
  final String id;
  final String name;
  final String? username;
  final String? profilePhotoUrl;

  const TimelineMentionModel({
    required this.id,
    required this.name,
    this.username,
    this.profilePhotoUrl,
  });

  factory TimelineMentionModel.fromJson(Map<String, dynamic> json) {
    final nestedUser = json['user'] is Map ? json['user'] as Map : null;
    final resolvedId =
        json['user_id'] ??
        json['peer_id'] ??
        json['member_id'] ??
        nestedUser?['id'] ??
        json['id'] ??
        '';
    final resolvedName =
        json['name'] ??
        json['display_name'] ??
        json['peer_name'] ??
        nestedUser?['display_name'] ??
        nestedUser?['name'] ??
        json['username'] ??
        '';
    return TimelineMentionModel(
      id: resolvedId.toString().replaceAll('id:', '').trim(),
      name: resolvedName.toString(),
      username: (json['username'] ?? nestedUser?['username']) as String?,
      profilePhotoUrl:
          (json['profile_photo_url'] ??
                  nestedUser?['profile_photo_url'] ??
                  json['photo_url'] ??
                  json['avatar'] ??
                  json['image'])
              as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (username != null) 'username': username,
      if (profilePhotoUrl != null) 'profile_photo_url': profilePhotoUrl,
    };
  }

  TimelineMentionEntity toEntity() {
    return TimelineMentionEntity(
      id: id,
      name: name,
      username: username,
      profilePhotoUrl: profilePhotoUrl,
    );
  }
}
