import '../../domain/entities/follower_entity.dart';

class FollowerModel extends FollowerEntity {
  const FollowerModel({
    required super.id,
    required super.name,
    super.username,
    super.profilePhotoUrl,
    super.designation,
    super.companyName,
    super.city,
    super.category,
    super.isFollowing = false,
    super.isVerified = false,
    super.isPro = false,
    super.isBookmarked = false,
    super.isOnline = false,
    super.connectionStatus = 'none',
    super.lifeImpactedCount = 0,
  });

  factory FollowerModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['follower'] is Map<String, dynamic>
        ? json['follower'] as Map<String, dynamic>
        : json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : json['member'] is Map<String, dynamic>
                ? json['member'] as Map<String, dynamic>
                : json['peer'] is Map<String, dynamic>
                    ? json['peer'] as Map<String, dynamic>
                    : json['following'] is Map<String, dynamic>
                        ? json['following'] as Map<String, dynamic>
                        : json;

    final id = (userMap['id'] ??
            userMap['user_id'] ??
            userMap['member_id'] ??
            userMap['peer_id'] ??
            json['id'] ??
            '')
        .toString();

    final fName = userMap['first_name']?.toString() ?? '';
    final lName = userMap['last_name']?.toString() ?? '';
    String name = (userMap['display_name'] ??
            userMap['name'] ??
            userMap['full_name'] ??
            '$fName $lName'.trim())
        .toString();
    if (name.isEmpty || name == 'null') {
      name = userMap['username']?.toString() ?? 'Peer';
    }

    final username = userMap['username']?.toString();
    final photo = (userMap['profile_photo_url'] ??
            userMap['profile_image_url'] ??
            userMap['profile_photo_image'] ??
            userMap['profile_image'] ??
            userMap['avatar'] ??
            json['profile_photo_url'] ??
            json['profile_image_url'])
        ?.toString();

    final designation = (userMap['designation'] ??
            userMap['position'] ??
            userMap['headline'] ??
            userMap['profession'] ??
            userMap['role'])
        ?.toString();

    final company = (userMap['company_name'] ??
            userMap['business_name'] ??
            userMap['company'])
        ?.toString();

    final city = (userMap['city'] ?? userMap['location'])?.toString();

    final category = (userMap['level4_category'] ??
            userMap['category'] ??
            userMap['business_sub_category'] ??
            userMap['business_type'])
        ?.toString();

    final isFollowing = json['is_following'] == true ||
        json['following'] == true ||
        json['is_followed_by_me'] == true ||
        userMap['is_following'] == true ||
        userMap['following'] == true ||
        userMap['is_followed_by_me'] == true;

    final isVerified = userMap['is_verified'] == true ||
        userMap['verified'] == true ||
        json['is_verified'] == true;

    final isPro = userMap['is_pro'] == true ||
        userMap['is_premium'] == true ||
        json['is_pro'] == true;

    final isBookmarked = userMap['is_bookmark'] == true ||
        userMap['is_bookmarked'] == true ||
        json['is_bookmark'] == true ||
        json['is_bookmarked'] == true;

    final isOnline = userMap['is_online'] == true ||
        userMap['is_online'] == 1 ||
        userMap['is_online'] == '1' ||
        userMap['is_online'] == 'true' ||
        userMap['online'] == true ||
        json['is_online'] == true ||
        json['is_online'] == 1 ||
        json['is_online'] == '1' ||
        json['is_online'] == 'true' ||
        json['online'] == true;

    String connStatus = 'none';
    if (json['is_connected'] == true ||
        userMap['is_connected'] == true ||
        json['is_approved'] == true ||
        userMap['is_approved'] == true ||
        json['connected_at'] != null) {
      connStatus = 'connected';
    } else if (json['connection_status'] != null &&
        json['connection_status'].toString().isNotEmpty &&
        json['connection_status'].toString() != 'null') {
      connStatus = json['connection_status'].toString();
    } else if (userMap['connection_status'] != null &&
        userMap['connection_status'].toString().isNotEmpty &&
        userMap['connection_status'].toString() != 'null') {
      connStatus = userMap['connection_status'].toString();
    } else if (json['is_requested'] == true || userMap['is_requested'] == true) {
      connStatus = 'pending_sent';
    }

    final lifeImpacted = (userMap['life_impacted_count'] as num?)?.toInt() ??
        (userMap['life_impacted'] as num?)?.toInt() ??
        (json['life_impacted_count'] as num?)?.toInt() ??
        0;

    return FollowerModel(
      id: id,
      name: name,
      username: username,
      profilePhotoUrl: photo,
      designation: designation,
      companyName: company,
      city: city,
      category: category,
      isFollowing: isFollowing,
      isVerified: isVerified,
      isPro: isPro,
      isBookmarked: isBookmarked,
      isOnline: isOnline,
      connectionStatus: connStatus,
      lifeImpactedCount: lifeImpacted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'profile_photo_url': profilePhotoUrl,
      'designation': designation,
      'company_name': companyName,
      'city': city,
      'category': category,
      'is_following': isFollowing,
      'is_verified': isVerified,
      'is_pro': isPro,
      'is_bookmarked': isBookmarked,
      'is_online': isOnline,
      'connection_status': connectionStatus,
      'life_impacted_count': lifeImpactedCount,
    };
  }

  FollowerEntity toEntity() => this;
}
