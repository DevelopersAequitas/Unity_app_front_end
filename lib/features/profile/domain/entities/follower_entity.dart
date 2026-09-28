import 'package:equatable/equatable.dart';
import '../../../peers/domain/entities/peer_entity.dart';

class FollowerEntity extends Equatable {
  final String id;
  final String name;
  final String? username;
  final String? profilePhotoUrl;
  final String? designation;
  final String? companyName;
  final String? city;
  final String? category;
  final bool isFollowing;
  final bool isVerified;
  final bool isPro;
  final bool isBookmarked;
  final bool isOnline;
  final String connectionStatus;
  final int lifeImpactedCount;

  const FollowerEntity({
    required this.id,
    required this.name,
    this.username,
    this.profilePhotoUrl,
    this.designation,
    this.companyName,
    this.city,
    this.category,
    this.isFollowing = false,
    this.isVerified = false,
    this.isPro = false,
    this.isBookmarked = false,
    this.isOnline = false,
    this.connectionStatus = 'none',
    this.lifeImpactedCount = 0,
  });

  PeerEntity toPeerEntity() {
    return PeerEntity(
      id: id,
      displayName: name,
      profilePhotoUrl: profilePhotoUrl,
      designation: designation,
      companyName: companyName,
      city: city,
      category: category,
      lifeImpactedCount: lifeImpactedCount,
      isVerified: isVerified,
      isBookmarked: isBookmarked,
      isFollowing: isFollowing,
      isPro: isPro,
      isOnline: isOnline,
      connectionStatus: connectionStatus,
    );
  }

  FollowerEntity copyWith({
    String? id,
    String? name,
    String? username,
    String? profilePhotoUrl,
    String? designation,
    String? companyName,
    String? city,
    String? category,
    bool? isFollowing,
    bool? isVerified,
    bool? isPro,
    bool? isBookmarked,
    bool? isOnline,
    String? connectionStatus,
    int? lifeImpactedCount,
  }) {
    return FollowerEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      designation: designation ?? this.designation,
      companyName: companyName ?? this.companyName,
      city: city ?? this.city,
      category: category ?? this.category,
      isFollowing: isFollowing ?? this.isFollowing,
      isVerified: isVerified ?? this.isVerified,
      isPro: isPro ?? this.isPro,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isOnline: isOnline ?? this.isOnline,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      lifeImpactedCount: lifeImpactedCount ?? this.lifeImpactedCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        username,
        profilePhotoUrl,
        designation,
        companyName,
        city,
        category,
        isFollowing,
        isVerified,
        isPro,
        isBookmarked,
        isOnline,
        connectionStatus,
        lifeImpactedCount,
      ];
}
