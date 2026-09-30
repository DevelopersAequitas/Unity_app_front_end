import 'package:equatable/equatable.dart';
import '../../../peers/domain/entities/peer_entity.dart';

class CircleLeaderEntity extends Equatable {
  final String id;
  final String? userId;
  final String name;
  final String? displayName;
  final String role;
  final String? roleName;
  final String? designation;
  final String? avatarUrl;
  final String? companyName;
  final String? city;
  final String? level4Category;
  final int? lifeImpactedCount;
  final String? leaderType; // 'circle' or 'regional'
  final String? region;
  final bool isAssigned;
  final bool isOnline;
  final bool isVerified;
  final bool isPro;
  final bool isFollowing;
  final bool isConnected;
  final String connectionStatus;
  final bool isRequested;
  final bool isBookmark;
  final bool canSendConnectionRequest;
  final int matchPercentage;

  const CircleLeaderEntity({
    required this.id,
    this.userId,
    required this.name,
    this.displayName,
    required this.role,
    this.roleName,
    this.designation,
    this.avatarUrl,
    this.companyName,
    this.city,
    this.level4Category,
    this.lifeImpactedCount,
    this.leaderType,
    this.region,
    this.isAssigned = true,
    this.isOnline = false,
    this.isVerified = false,
    this.isPro = false,
    this.isFollowing = false,
    this.isConnected = false,
    this.connectionStatus = 'none',
    this.isRequested = false,
    this.isBookmark = false,
    this.canSendConnectionRequest = true,
    this.matchPercentage = 0,
  });

  String get effectiveName {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!.trim();
    }
    return name.isNotEmpty ? name : 'Leader';
  }

  String get effectiveRole {
    if (roleName != null && roleName!.trim().isNotEmpty) {
      return roleName!.trim();
    }
    if (designation != null && designation!.trim().isNotEmpty) {
      return designation!.trim();
    }
    return role;
  }

  String get effectiveRoleBadge {
    if (designation != null && designation!.trim().isNotEmpty) {
      return designation!.trim();
    }
    if (roleName != null && roleName!.trim().isNotEmpty) {
      return roleName!.trim();
    }
    return role;
  }

  CircleLeaderEntity copyWith({
    String? id,
    String? userId,
    String? name,
    String? displayName,
    String? role,
    String? roleName,
    String? designation,
    String? avatarUrl,
    String? companyName,
    String? city,
    String? level4Category,
    int? lifeImpactedCount,
    String? leaderType,
    String? region,
    bool? isAssigned,
    bool? isOnline,
    bool? isVerified,
    bool? isPro,
    bool? isFollowing,
    bool? isConnected,
    String? connectionStatus,
    bool? isRequested,
    bool? isBookmark,
    bool? canSendConnectionRequest,
    int? matchPercentage,
  }) {
    return CircleLeaderEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      roleName: roleName ?? this.roleName,
      designation: designation ?? this.designation,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      companyName: companyName ?? this.companyName,
      city: city ?? this.city,
      level4Category: level4Category ?? this.level4Category,
      lifeImpactedCount: lifeImpactedCount ?? this.lifeImpactedCount,
      leaderType: leaderType ?? this.leaderType,
      region: region ?? this.region,
      isAssigned: isAssigned ?? this.isAssigned,
      isOnline: isOnline ?? this.isOnline,
      isVerified: isVerified ?? this.isVerified,
      isPro: isPro ?? this.isPro,
      isFollowing: isFollowing ?? this.isFollowing,
      isConnected: isConnected ?? this.isConnected,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      isRequested: isRequested ?? this.isRequested,
      isBookmark: isBookmark ?? this.isBookmark,
      canSendConnectionRequest:
          canSendConnectionRequest ?? this.canSendConnectionRequest,
      matchPercentage: matchPercentage ?? this.matchPercentage,
    );
  }

  PeerEntity toPeerEntity() {
    return PeerEntity(
      id: userId ?? id,
      displayName: effectiveName,
      profilePhotoUrl: avatarUrl,
      companyName: companyName,
      city: city,
      designation: effectiveRole,
      category: level4Category,
      lifeImpactedCount: lifeImpactedCount,
      isVerified: isVerified,
      isPro: isPro,
      isFollowing: isFollowing,
      isOnline: isOnline,
      connectionStatus: connectionStatus,
      isBookmarked: isBookmark,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    displayName,
    role,
    roleName,
    designation,
    avatarUrl,
    companyName,
    city,
    level4Category,
    lifeImpactedCount,
    leaderType,
    region,
    isAssigned,
    isOnline,
    isVerified,
    isPro,
    isFollowing,
    isConnected,
    connectionStatus,
    isRequested,
    isBookmark,
    canSendConnectionRequest,
    matchPercentage,
  ];
}

