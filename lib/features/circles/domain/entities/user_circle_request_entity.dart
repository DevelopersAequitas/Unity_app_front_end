import 'package:equatable/equatable.dart';
import 'circle_category_entity.dart';

class RecommendedPeerEntity extends Equatable {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? businessName;
  final int? categoryId;
  final String? categoryName;
  final int? subcategoryId;
  final String? subcategoryName;
  final String? source;
  final String? interestLevel; // 'high' | 'medium' | 'low'
  final String? userId;
  final bool hasJoinedUnity;
  final String unityJoinStatus; // 'joined' | 'not_joined'
  final DateTime? unityJoinedAt;
  final bool hasJoinedCircle;
  final String circleJoinStatus; // 'joined' | 'not_joined' | 'request_sent'
  final DateTime? circleJoinedAt;
  final String? circleRole;
  final String? profilePhotoUrl;
  final bool isPeer;
  final int activeCirclesCount;
  final bool canJoin;
  final String? statusTag;

  const RecommendedPeerEntity({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.businessName,
    this.categoryId,
    this.categoryName,
    this.subcategoryId,
    this.subcategoryName,
    this.source = 'manual',
    this.interestLevel = 'high',
    this.userId,
    this.hasJoinedUnity = false,
    this.unityJoinStatus = 'not_joined',
    this.unityJoinedAt,
    this.hasJoinedCircle = false,
    this.circleJoinStatus = 'not_joined',
    this.circleJoinedAt,
    this.circleRole,
    this.profilePhotoUrl,
    this.isPeer = false,
    this.activeCirclesCount = 0,
    this.canJoin = true,
    this.statusTag,
  });

  bool get isComplete =>
      name.trim().isNotEmpty &&
      phone != null &&
      phone!.trim().isNotEmpty &&
      businessName != null &&
      businessName!.trim().isNotEmpty &&
      categoryId != null;

  Map<String, dynamic> toJson() => {
    'source': source ?? 'manual',
    'name': name.trim(),
    if (phone != null && phone!.trim().isNotEmpty) 'phone': phone!.trim(),
    if (email != null && email!.trim().isNotEmpty) 'email': email!.trim(),
    if (businessName != null && businessName!.trim().isNotEmpty)
      'business_name': businessName!.trim(),
    if (categoryId != null) 'category_id': categoryId,
    'subcategory_id': subcategoryId,
    'interest_level': interestLevel ?? 'high',
  };

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    email,
    businessName,
    categoryId,
    categoryName,
    interestLevel,
    userId,
    hasJoinedUnity,
    unityJoinStatus,
    hasJoinedCircle,
    circleJoinStatus,
    profilePhotoUrl,
    isPeer,
    activeCirclesCount,
    canJoin,
    statusTag,
  ];
}

class PeerCheckEntity extends Equatable {
  final bool isPeer;
  final String? userId;
  final String? name;
  final String? businessName;
  final int? categoryId;
  final String? categoryName;
  final int? subcategoryId;
  final String? subcategoryName;
  final int activeCirclesCount;
  final bool isMaxCirclesReached;
  final String? warning;
  final String? avatarUrl;
  final bool canJoin;
  final String? statusTag;

  const PeerCheckEntity({
    this.isPeer = false,
    this.userId,
    this.name,
    this.businessName,
    this.categoryId,
    this.categoryName,
    this.subcategoryId,
    this.subcategoryName,
    this.activeCirclesCount = 0,
    this.isMaxCirclesReached = false,
    this.warning,
    this.avatarUrl,
    this.canJoin = true,
    this.statusTag,
  });

  @override
  List<Object?> get props => [
    isPeer,
    userId,
    name,
    businessName,
    categoryId,
    categoryName,
    activeCirclesCount,
    canJoin,
    statusTag,
  ];
}

class UserCircleRequestConfigEntity extends Equatable {
  final int minimumRecommendedPeersRequired;
  final String message;
  final List<CircleCategoryEntity> categories;

  const UserCircleRequestConfigEntity({
    this.minimumRecommendedPeersRequired = 40,
    this.message =
        'You need to recommend at least 40 peers to build your own circle.',
    this.categories = const [],
  });

  @override
  List<Object?> get props => [
    minimumRecommendedPeersRequired,
    message,
    categories,
  ];
}

class UserCircleRequestSummaryEntity extends Equatable {
  final int totalPeers;
  final int joinedUnityCount;
  final int joinedCircleCount;
  final int notJoinedUnityCount;

  const UserCircleRequestSummaryEntity({
    this.totalPeers = 0,
    this.joinedUnityCount = 0,
    this.joinedCircleCount = 0,
    this.notJoinedUnityCount = 0,
  });

  @override
  List<Object?> get props => [
    totalPeers,
    joinedUnityCount,
    joinedCircleCount,
    notJoinedUnityCount,
  ];
}

class UserCircleRequestEntity extends Equatable {
  final String id;
  final String circleName;
  final int categoryId;
  final CircleCategoryEntity? category;
  final String? description;
  final String? city;
  final String? country;
  final String? circleType;
  final String? founderBusinessName;
  final int? founderSubcategoryId;
  final String? founderSubcategoryName;
  final int? targetFirstMeetingDays;
  final String? preferredDay;
  final String? preferredWeek;
  final String? preferredTimeSlot;
  final String? locality;
  final String? language;
  final String? directorName;
  final String? directorPhone;
  final String? meetingMode;
  final String? meetingFrequency;
  final String status;
  final int recommendedPeersCount;
  final int minimumRequired;
  final bool hasMinimumRecommendedPeers;
  final int remainingRecommendedPeers;
  final UserCircleRequestSummaryEntity summary;
  final List<RecommendedPeerEntity> recommendedPeers;
  final String? createdCircleId;
  final DateTime? circleCreatedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserCircleRequestEntity({
    required this.id,
    required this.circleName,
    required this.categoryId,
    this.category,
    this.description,
    this.city,
    this.country,
    this.circleType,
    this.founderBusinessName,
    this.founderSubcategoryId,
    this.founderSubcategoryName,
    this.targetFirstMeetingDays,
    this.preferredDay,
    this.preferredWeek,
    this.preferredTimeSlot,
    this.locality,
    this.language,
    this.directorName,
    this.directorPhone,
    this.meetingMode,
    this.meetingFrequency,
    this.status = 'pending',
    this.recommendedPeersCount = 0,
    this.minimumRequired = 40,
    this.hasMinimumRecommendedPeers = false,
    this.remainingRecommendedPeers = 40,
    this.summary = const UserCircleRequestSummaryEntity(),
    this.recommendedPeers = const [],
    this.createdCircleId,
    this.circleCreatedAt,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isCancelled => status.toLowerCase() == 'cancelled';
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isUnderReview => status.toLowerCase() == 'under_review';

  UserCircleRequestEntity copyWith({
    String? status,
    List<RecommendedPeerEntity>? recommendedPeers,
    int? recommendedPeersCount,
    UserCircleRequestSummaryEntity? summary,
  }) {
    return UserCircleRequestEntity(
      id: id,
      circleName: circleName,
      categoryId: categoryId,
      category: category,
      description: description,
      city: city,
      country: country,
      circleType: circleType,
      founderBusinessName: founderBusinessName,
      founderSubcategoryId: founderSubcategoryId,
      founderSubcategoryName: founderSubcategoryName,
      targetFirstMeetingDays: targetFirstMeetingDays,
      preferredDay: preferredDay,
      preferredWeek: preferredWeek,
      preferredTimeSlot: preferredTimeSlot,
      locality: locality,
      language: language,
      directorName: directorName,
      directorPhone: directorPhone,
      meetingMode: meetingMode,
      meetingFrequency: meetingFrequency,
      status: status ?? this.status,
      recommendedPeersCount:
          recommendedPeersCount ?? this.recommendedPeersCount,
      minimumRequired: minimumRequired,
      hasMinimumRecommendedPeers: hasMinimumRecommendedPeers,
      remainingRecommendedPeers: remainingRecommendedPeers,
      summary: summary ?? this.summary,
      recommendedPeers: recommendedPeers ?? this.recommendedPeers,
      createdCircleId: createdCircleId,
      circleCreatedAt: circleCreatedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    circleName,
    categoryId,
    category,
    description,
    city,
    country,
    meetingMode,
    meetingFrequency,
    status,
    recommendedPeersCount,
    minimumRequired,
    hasMinimumRecommendedPeers,
    remainingRecommendedPeers,
    summary,
    recommendedPeers,
    createdCircleId,
    circleCreatedAt,
    createdAt,
    updatedAt,
  ];
}
