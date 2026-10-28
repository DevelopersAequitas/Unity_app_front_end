import '../../domain/entities/intro_video_entity.dart';

class IntroVideoModel extends IntroVideoEntity {
  const IntroVideoModel({
    required super.id,
    required super.userId,
    super.firstName,
    super.lastName,
    required super.displayName,
    required super.name,
    super.email,
    super.phone,
    super.companyName,
    super.designation,
    super.cityName,
    super.level4Category,
    super.profilePhotoUrl,
    super.introVideoId,
    required super.introVideoUrl,
    super.lifeImpactedCount,
    super.likesCount,
    super.isLiked,
    super.isConnected,
    super.connectionStatus,
    super.isRequested,
    super.canSendConnectionRequest,
    super.isPro,
    super.isVerified,
    super.isFollowing,
    super.isBookmarked,
    super.createdAt,
    super.updatedAt,
  });

  factory IntroVideoModel.fromJson(Map<String, dynamic> json) {
    return IntroVideoModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? json['id']?.toString() ?? '',
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      displayName: json['display_name']?.toString() ??
          json['name']?.toString() ??
          'Unknown Member',
      name: json['name']?.toString() ??
          json['display_name']?.toString() ??
          'Unknown Member',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      companyName: json['company_name']?.toString(),
      designation: json['designation']?.toString(),
      cityName: json['city_name']?.toString(),
      level4Category: json['level4_category']?.toString(),
      profilePhotoUrl: json['profile_photo_url']?.toString() ??
          json['avatar_url']?.toString(),
      introVideoId: json['intro_video_id']?.toString() ??
          json['video_id']?.toString(),
      introVideoUrl: json['intro_video_url']?.toString() ??
          json['video_url']?.toString() ??
          json['url']?.toString() ??
          '',
      lifeImpactedCount:
          (json['life_impacted_count'] as num?)?.toInt() ?? 0,
      likesCount: (json['likes_count'] as num?)?.toInt() ??
          (json['like_count'] as num?)?.toInt() ??
          0,
      isLiked: json['is_liked'] == true || json['is_like'] == true,
      isConnected: json['is_connected'] == true,
      connectionStatus: json['connection_status']?.toString(),
      isRequested: json['is_requested'] == true,
      canSendConnectionRequest: json['can_send_connection_request'] == true,
      isPro: json['is_pro'] == true,
      isVerified: json['is_verified'] == true,
      isFollowing: json['is_following'] == true,
      isBookmarked: json['is_bookmarked'] == true,
      createdAt: json['created_at']?.toString() ??
          json['createdAt']?.toString() ??
          json['published_at']?.toString() ??
          json['video_created_at']?.toString() ??
          json['date']?.toString() ??
          json['timestamp']?.toString(),
      updatedAt: json['updated_at']?.toString() ??
          json['updatedAt']?.toString() ??
          json['video_updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'first_name': firstName,
        'last_name': lastName,
        'display_name': displayName,
        'name': name,
        'email': email,
        'phone': phone,
        'company_name': companyName,
        'designation': designation,
        'city_name': cityName,
        'level4_category': level4Category,
        'profile_photo_url': profilePhotoUrl,
        'intro_video_id': introVideoId,
        'intro_video_url': introVideoUrl,
        'life_impacted_count': lifeImpactedCount,
        'likes_count': likesCount,
        'is_liked': isLiked,
        'is_connected': isConnected,
        'connection_status': connectionStatus,
        'is_requested': isRequested,
        'can_send_connection_request': canSendConnectionRequest,
        'is_pro': isPro,
        'is_verified': isVerified,
        'is_following': isFollowing,
        'is_bookmarked': isBookmarked,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}
