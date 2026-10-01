import '../../../peers/data/models/peer_model.dart';
import '../../domain/entities/profile_view_item_entity.dart';

class ProfileViewItemModel extends ProfileViewItemEntity {
  const ProfileViewItemModel({
    required super.id,
    super.viewedAt,
    required super.viewer,
  });

  factory ProfileViewItemModel.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] ?? json['view_id'] ?? json['uuid'] ?? '').toString();

    DateTime? viewedDate;
    final rawDate = json['viewed_at'] ?? json['created_at'] ?? json['updated_at'];
    if (rawDate != null) {
      try {
        viewedDate = DateTime.tryParse(rawDate.toString())?.toLocal();
      } catch (_) {}
    }

    final viewerMap = json['viewer'] is Map<String, dynamic>
        ? json['viewer'] as Map<String, dynamic>
        : (json['viewer'] is Map
            ? Map<String, dynamic>.from(json['viewer'] as Map)
            : (json['user'] is Map
                ? Map<String, dynamic>.from(json['user'] as Map)
                : (json['peer'] is Map
                    ? Map<String, dynamic>.from(json['peer'] as Map)
                    : json)));

    final viewerEntity = PeerModel.fromJson(viewerMap).toEntity();

    return ProfileViewItemModel(
      id: rawId.isNotEmpty ? rawId : viewerEntity.id,
      viewedAt: viewedDate,
      viewer: viewerEntity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'viewed_at': viewedAt?.toIso8601String(),
      'viewer': PeerModel(
        id: viewer.id,
        displayName: viewer.displayName,
        firstName: viewer.firstName,
        lastName: viewer.lastName,
        profilePhotoUrl: viewer.profilePhotoUrl,
        companyName: viewer.companyName,
        city: viewer.city,
        designation: viewer.designation,
        category: viewer.category,
        lifeImpactedCount: viewer.lifeImpactedCount,
        isVerified: viewer.isVerified,
        isBookmarked: viewer.isBookmarked,
        isFollowing: viewer.isFollowing,
        isPro: viewer.isPro,
        isOnline: viewer.isOnline,
        connectionStatus: viewer.connectionStatus,
      ).toJson(),
    };
  }
}
