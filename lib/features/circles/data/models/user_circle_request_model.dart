import '../../domain/entities/user_circle_request_entity.dart';
import 'circle_category_model.dart';

class RecommendedPeerModel extends RecommendedPeerEntity {
  const RecommendedPeerModel({
    required super.id,
    required super.name,
    super.phone,
    super.email,
    super.businessName,
    super.categoryId,
    super.categoryName,
    super.subcategoryId,
    super.subcategoryName,
    super.source = 'manual',
    super.interestLevel = 'high',
    super.userId,
    super.hasJoinedUnity = false,
    super.unityJoinStatus = 'not_joined',
    super.unityJoinedAt,
    super.hasJoinedCircle = false,
    super.circleJoinStatus = 'not_joined',
    super.circleJoinedAt,
    super.circleRole,
    super.profilePhotoUrl,
    super.isPeer = false,
    super.activeCirclesCount = 0,
    super.canJoin = true,
    super.statusTag,
  });

  factory RecommendedPeerModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    final unityUser = json['unity_user'] is Map<String, dynamic>
        ? json['unity_user'] as Map<String, dynamic>
        : null;

    final profilePhoto = unityUser?['profile_photo_url']?.toString() ??
        json['profile_photo_url']?.toString();

    final catId = json['category_id'] is num
        ? (json['category_id'] as num).toInt()
        : int.tryParse(json['category_id']?.toString() ?? '');

    final subCatId = json['subcategory_id'] is num
        ? (json['subcategory_id'] as num).toInt()
        : int.tryParse(json['subcategory_id']?.toString() ?? '');

    return RecommendedPeerModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      businessName: json['business_name']?.toString(),
      categoryId: catId,
      categoryName: json['category_name']?.toString() ??
          (json['category'] is Map ? json['category']['name']?.toString() : null),
      subcategoryId: subCatId,
      subcategoryName: json['subcategory_name']?.toString() ??
          (json['subcategory'] is Map ? json['subcategory']['name']?.toString() : null),
      source: json['source']?.toString() ?? 'manual',
      interestLevel: json['interest_level']?.toString() ?? 'high',
      userId: json['user_id']?.toString() ?? unityUser?['id']?.toString(),
      hasJoinedUnity: json['has_joined_unity'] == true,
      unityJoinStatus: json['unity_join_status']?.toString() ??
          (json['has_joined_unity'] == true ? 'joined' : 'not_joined'),
      unityJoinedAt: parseDate(json['unity_joined_at']),
      hasJoinedCircle: json['has_joined_circle'] == true,
      circleJoinStatus: json['circle_join_status']?.toString() ??
          (json['has_joined_circle'] == true ? 'joined' : 'not_joined'),
      circleJoinedAt: parseDate(json['circle_joined_at']),
      circleRole: json['circle_role']?.toString(),
      profilePhotoUrl: profilePhoto,
    );
  }
}

class PeerCheckModel extends PeerCheckEntity {
  const PeerCheckModel({
    super.isPeer = false,
    super.userId,
    super.name,
    super.businessName,
    super.categoryId,
    super.categoryName,
    super.subcategoryId,
    super.subcategoryName,
    super.activeCirclesCount = 0,
    super.isMaxCirclesReached = false,
    super.warning,
    super.avatarUrl,
    super.canJoin = true,
    super.statusTag,
  });

  factory PeerCheckModel.fromJson(Map<String, dynamic> json) {
    final catId = json['category_id'] is num
        ? (json['category_id'] as num).toInt()
        : int.tryParse(json['category_id']?.toString() ?? '');

    final subCatId = json['subcategory_id'] is num
        ? (json['subcategory_id'] as num).toInt()
        : int.tryParse(json['subcategory_id']?.toString() ?? '');

    final circlesCount = json['active_circles_count'] is num
        ? (json['active_circles_count'] as num).toInt()
        : 0;

    final isMax = json['is_max_circles_reached'] == true;

    return PeerCheckModel(
      isPeer: json['is_peer'] == true,
      userId: json['user_id']?.toString(),
      name: json['name']?.toString(),
      businessName: json['business_name']?.toString(),
      categoryId: catId,
      categoryName: json['category_name']?.toString(),
      subcategoryId: subCatId,
      subcategoryName: json['subcategory_name']?.toString(),
      activeCirclesCount: circlesCount,
      isMaxCirclesReached: isMax,
      warning: json['warning']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      canJoin: json['can_join'] != false && !isMax,
      statusTag: json['status_tag']?.toString(),
    );
  }
}

class UserCircleRequestConfigModel extends UserCircleRequestConfigEntity {
  const UserCircleRequestConfigModel({
    super.minimumRecommendedPeersRequired = 40,
    super.message =
        'You need to recommend at least 40 peers to build your own circle.',
    super.categories = const [],
  });

  factory UserCircleRequestConfigModel.fromJson(Map<String, dynamic> json) {
    final rawCats = json['categories'];
    final List<CircleCategoryModel> categories = [];
    if (rawCats is List) {
      for (final item in rawCats) {
        if (item is Map<String, dynamic>) {
          categories.add(CircleCategoryModel.fromJson(item));
        }
      }
    }

    int parseInt(dynamic val, int fallback) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    return UserCircleRequestConfigModel(
      minimumRecommendedPeersRequired: parseInt(
        json['minimum_recommended_peers_required'] ??
            json['recommended_peers_required'],
        40,
      ),
      message: json['message']?.toString() ??
          'You need to recommend at least 40 peers to build your own circle.',
      categories: categories,
    );
  }
}

class UserCircleRequestSummaryModel extends UserCircleRequestSummaryEntity {
  const UserCircleRequestSummaryModel({
    super.totalPeers = 0,
    super.joinedUnityCount = 0,
    super.joinedCircleCount = 0,
    super.notJoinedUnityCount = 0,
  });

  factory UserCircleRequestSummaryModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return UserCircleRequestSummaryModel(
      totalPeers: parseInt(json['total_peers']),
      joinedUnityCount: parseInt(json['joined_unity_count']),
      joinedCircleCount: parseInt(json['joined_circle_count']),
      notJoinedUnityCount: parseInt(json['not_joined_unity_count']),
    );
  }
}

class UserCircleRequestModel extends UserCircleRequestEntity {
  const UserCircleRequestModel({
    required super.id,
    required super.circleName,
    required super.categoryId,
    super.category,
    super.description,
    super.city,
    super.country = 'India',
    super.circleType,
    super.founderBusinessName,
    super.founderSubcategoryId,
    super.founderSubcategoryName,
    super.targetFirstMeetingDays,
    super.preferredDay,
    super.preferredWeek,
    super.preferredTimeSlot,
    super.locality,
    super.language,
    super.directorName,
    super.directorPhone,
    super.meetingMode = 'hybrid',
    super.meetingFrequency = 'monthly',
    super.status = 'pending',
    super.recommendedPeersCount = 0,
    super.minimumRequired = 40,
    super.hasMinimumRecommendedPeers = false,
    super.remainingRecommendedPeers = 40,
    super.summary = const UserCircleRequestSummaryEntity(),
    super.recommendedPeers = const [],
    super.createdCircleId,
    super.circleCreatedAt,
    super.createdAt,
    super.updatedAt,
  });

  factory UserCircleRequestModel.fromJson(Map<String, dynamic> raw) {
    // Some endpoints wrap the main object in 'request'
    final json = raw['request'] is Map<String, dynamic>
        ? {
            ...Map<String, dynamic>.from(raw['request'] as Map<String, dynamic>),
            ...raw,
          }
        : raw;

    int parseInt(dynamic val, [int fallback = 0]) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    CircleCategoryModel? cat;
    if (json['category'] is Map<String, dynamic>) {
      cat = CircleCategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      );
    }

    final rawPeers = json['recommended_peers'] ??
        json['recommendedPeers'] ??
        json['nominees'] ??
        json['peers'];
    final List<RecommendedPeerModel> peers = [];
    if (rawPeers is List) {
      for (final p in rawPeers) {
        if (p is Map<String, dynamic>) {
          peers.add(RecommendedPeerModel.fromJson(p));
        }
      }
    }

    final count = parseInt(json['recommended_peers_count'], peers.length);

    UserCircleRequestSummaryModel summary;
    if (json['summary'] is Map<String, dynamic>) {
      summary = UserCircleRequestSummaryModel.fromJson(
        json['summary'] as Map<String, dynamic>,
      );
    } else {
      final joinedU = parseInt(
        json['recommended_peers_joined_unity_count'],
        peers.where((p) => p.hasJoinedUnity).length,
      );
      final joinedC = parseInt(
        json['recommended_peers_joined_circle_count'],
        peers.where((p) => p.hasJoinedCircle).length,
      );
      summary = UserCircleRequestSummaryModel(
        totalPeers: count > 0 ? count : peers.length,
        joinedUnityCount: joinedU,
        joinedCircleCount: joinedC,
        notJoinedUnityCount:
            (count - joinedU) > 0 ? (count - joinedU) : 0,
      );
    }

    final circleType = json['circle_type']?.toString();
    final founderBiz = json['founder_business_name']?.toString() ??
        json['business_name']?.toString();
    final founderSubId = parseInt(
      json['founder_subcategory_id'] ?? json['subcategory_id'],
      0,
    );
    final founderSubName = json['founder_subcategory_name']?.toString() ??
        (json['founder_subcategory'] is Map
            ? json['founder_subcategory']['name']?.toString()
            : null) ??
        json['subcategory_name']?.toString();
    final targetMeetingDays = parseInt(
      json['target_first_meeting_days'] ?? json['target_days'],
      0,
    );
    final prefDay = json['preferred_day']?.toString() ??
        json['preferred_meeting_day']?.toString() ??
        json['meeting_day']?.toString();
    final prefWeek = json['preferred_week']?.toString() ??
        json['preferred_meeting_week']?.toString() ??
        json['meeting_week']?.toString();
    final prefSlot = json['preferred_time_slot']?.toString() ??
        json['time_slot']?.toString() ??
        json['meeting_time']?.toString();
    final locality = json['locality']?.toString() ??
        json['area']?.toString();
    final language = json['language']?.toString();
    final dirName = json['director_name']?.toString() ??
        (json['director'] is Map ? json['director']['name']?.toString() : null);
    final dirPhone = json['director_phone']?.toString() ??
        (json['director'] is Map ? json['director']['phone']?.toString() : null);

    final minReq = parseInt(
      json['minimum_required'] ?? json['minimum_peers_required'],
      40,
    );

    return UserCircleRequestModel(
      id: json['id']?.toString() ?? '',
      circleName: json['circle_name']?.toString() ?? '',
      categoryId: parseInt(json['category_id'], 0),
      category: cat,
      description: json['description']?.toString(),
      city: json['city']?.toString(),
      country: json['country']?.toString() ?? 'India',
      circleType: circleType,
      founderBusinessName: founderBiz,
      founderSubcategoryId: founderSubId > 0 ? founderSubId : null,
      founderSubcategoryName: founderSubName,
      targetFirstMeetingDays: targetMeetingDays > 0 ? targetMeetingDays : null,
      preferredDay: prefDay,
      preferredWeek: prefWeek,
      preferredTimeSlot: prefSlot,
      locality: locality,
      language: language,
      directorName: dirName,
      directorPhone: dirPhone,
      meetingMode: json['meeting_mode']?.toString() ?? 'hybrid',
      meetingFrequency: json['meeting_frequency']?.toString() ?? 'monthly',
      status: json['status']?.toString() ?? 'pending',
      recommendedPeersCount: count,
      minimumRequired: minReq,
      hasMinimumRecommendedPeers: json['has_minimum_recommended_peers'] == true ||
          count >= minReq,
      remainingRecommendedPeers: parseInt(
        json['remaining_recommended_peers'],
        (minReq - count) > 0 ? (minReq - count) : 0,
      ),
      summary: summary,
      recommendedPeers: peers,
      createdCircleId: json['created_circle_id']?.toString(),
      circleCreatedAt: parseDate(json['circle_created_at']),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }
}

