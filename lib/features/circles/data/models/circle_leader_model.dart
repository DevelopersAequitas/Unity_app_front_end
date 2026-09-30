import '../../domain/entities/circle_leader_entity.dart';

class CircleLeaderModel extends CircleLeaderEntity {
  const CircleLeaderModel({
    required super.id,
    super.userId,
    required super.name,
    super.displayName,
    required super.role,
    super.roleName,
    super.designation,
    super.companyName,
    super.city,
    super.level4Category,
    super.lifeImpactedCount,
    super.avatarUrl,
    super.leaderType,
    super.region,
    super.isAssigned = true,
    super.isOnline = false,
    super.isVerified = false,
    super.isPro = false,
    super.isFollowing = false,
    super.isConnected = false,
    super.connectionStatus = 'none',
    super.isRequested = false,
    super.isBookmark = false,
    super.canSendConnectionRequest = true,
    super.matchPercentage = 0,
  });

  factory CircleLeaderModel.fromJson(
    Map<String, dynamic> json, [
    String? defaultType,
  ]) {
    final userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : (json['peer'] is Map<String, dynamic>
            ? json['peer'] as Map<String, dynamic>
            : json);

    final rawName = userMap['display_name']?.toString() ??
        userMap['name']?.toString() ??
        json['display_name']?.toString() ??
        json['name']?.toString() ??
        (userMap['first_name'] != null
            ? '${userMap['first_name']} ${userMap['last_name'] ?? ''}'.trim()
            : 'Leader');

    final roleCode =
        json['role']?.toString() ?? userMap['role']?.toString() ?? 'leader';
    final roleTitle =
        json['role_name']?.toString() ?? json['role_title']?.toString();
    final des =
        json['designation']?.toString() ?? userMap['designation']?.toString();

    final isOnline = userMap['is_online'] == true ||
        userMap['is_online'] == 1 ||
        userMap['is_online']?.toString() == '1' ||
        userMap['is_online']?.toString() == 'true' ||
        userMap['online'] == true ||
        json['is_online'] == true ||
        json['is_online'] == 1 ||
        json['is_online']?.toString() == '1' ||
        json['is_online']?.toString() == 'true' ||
        json['online'] == true;

    final isVerified =
        userMap['is_verified'] == true || json['is_verified'] == true;
    final isPro = userMap['is_pro'] == true || json['is_pro'] == true;
    final isFollowing =
        userMap['is_following'] == true || json['is_following'] == true;
    final isConnected =
        userMap['is_connected'] == true || json['is_connected'] == true;
    final isRequested =
        userMap['is_requested'] == true || json['is_requested'] == true;
    final isBookmark = userMap['is_bookmark'] == true ||
        json['is_bookmark'] == true ||
        userMap['is_bookmarked'] == true;
    final connStatus = userMap['connection_status']?.toString() ??
        json['connection_status']?.toString() ??
        (isConnected ? 'connected' : 'none');
    final canConnect = userMap['can_send_connection_request'] != false &&
        json['can_send_connection_request'] != false;
    final matchPct = (userMap['match_percentage'] as num?)?.toInt() ??
        (json['match_percentage'] as num?)?.toInt() ??
        0;

    String? cityText;
    if (userMap['city'] is Map<String, dynamic>) {
      cityText = userMap['city']['name']?.toString();
    } else if (userMap['city'] != null &&
        userMap['city'].toString().trim().isNotEmpty) {
      cityText = userMap['city']?.toString();
    } else if (userMap['city_name'] != null &&
        userMap['city_name'].toString().trim().isNotEmpty) {
      cityText = userMap['city_name']?.toString();
    } else if (json['city'] != null) {
      cityText = json['city']?.toString();
    }

    final avatar = userMap['profile_photo_url']?.toString() ??
        userMap['profile_photo_image']?.toString() ??
        userMap['avatar_url']?.toString() ??
        json['profile_photo_url']?.toString() ??
        json['profile_photo_image']?.toString() ??
        json['avatar_url']?.toString();

    final company = userMap['company_name']?.toString() ??
        userMap['company']?.toString() ??
        json['company_name']?.toString();

    String? lvl4;
    if (userMap['categories'] is List &&
        (userMap['categories'] as List).isNotEmpty) {
      final firstCat = (userMap['categories'] as List).first;
      if (firstCat is Map<String, dynamic>) {
        if (firstCat['level4_category'] is Map<String, dynamic>) {
          lvl4 = firstCat['level4_category']['name']?.toString();
        } else if (firstCat['level3_category'] is Map<String, dynamic>) {
          lvl4 = firstCat['level3_category']['name']?.toString();
        }
      }
    }
    lvl4 ??= userMap['level4_category']?.toString() ??
        userMap['business_sub_category']?.toString() ??
        userMap['business_category_name']?.toString() ??
        json['level4_category']?.toString();

    int? lifeImpact;
    if (userMap['life_impacted_count'] is num) {
      lifeImpact = (userMap['life_impacted_count'] as num).toInt();
    } else if (userMap['life_impacted_count'] != null) {
      lifeImpact = int.tryParse(userMap['life_impacted_count'].toString());
    }

    final resolvedId = userMap['id']?.toString() ??
        json['user_id']?.toString() ??
        json['id']?.toString() ??
        '';

    return CircleLeaderModel(
      id: resolvedId,
      userId: userMap['id']?.toString() ?? json['user_id']?.toString(),
      name: rawName.isEmpty ? 'Leader' : rawName,
      displayName: userMap['display_name']?.toString(),
      role: roleCode,
      roleName: roleTitle,
      designation: des ?? roleTitle ?? roleCode,
      companyName: company,
      city: cityText,
      level4Category: lvl4,
      lifeImpactedCount: lifeImpact,
      avatarUrl: avatar,
      leaderType: json['leader_type']?.toString() ?? defaultType ?? 'circle',
      region: json['region']?.toString() ?? json['region_name']?.toString(),
      isAssigned: json['is_assigned'] != false,
      isOnline: isOnline,
      isVerified: isVerified,
      isPro: isPro,
      isFollowing: isFollowing,
      isConnected: isConnected,
      connectionStatus: connStatus,
      isRequested: isRequested,
      isBookmark: isBookmark,
      canSendConnectionRequest: canConnect,
      matchPercentage: matchPct,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'display_name': displayName,
      'role': role,
      'role_name': roleName,
      'designation': designation,
      'company_name': companyName,
      'city': city,
      'level4_category': level4Category,
      'avatar_url': avatarUrl,
      'leader_type': leaderType,
      'region': region,
      'is_assigned': isAssigned,
      'is_online': isOnline,
      'is_verified': isVerified,
      'is_pro': isPro,
      'is_following': isFollowing,
      'is_connected': isConnected,
      'connection_status': connectionStatus,
      'is_requested': isRequested,
      'is_bookmark': isBookmark,
      'can_send_connection_request': canSendConnectionRequest,
      'match_percentage': matchPercentage,
    };
  }
}

