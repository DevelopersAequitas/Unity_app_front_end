import 'package:equatable/equatable.dart';
import '../../../peers/domain/entities/peer_entity.dart';

class CircleMemberEntity extends Equatable {
  final String id;
  final String? userId;
  final String name;
  final String? displayName;
  final String? role;
  final String? designation;
  final String? companyName;
  final String? avatarUrl;
  final bool isLeader;
  final String? city;
  final String? businessCategory;
  final String? businessSubCategory;
  final String? level4Category;
  final String? membershipStatus;
  final int? lifeImpactedCount;
  final bool isPro;
  final bool isFollowing;
  final bool isConnected;
  final String connectionStatus;
  final bool isRequested;
  final bool isBookmark;
  final bool isOnline;
  final int p2pMeetingsCount;
  final int businessDealsCount;
  final int businessDealsGiven;
  final int testimonialsCount;
  final int testimonialsGiven;
  final int referralsCount;
  final int referralsGiven;
  final int referralsAsks;
  final int collaborationsCount;
  final int getHelpCount;
  final int badgesCount;

  const CircleMemberEntity({
    required this.id,
    this.userId,
    required this.name,
    this.displayName,
    this.role,
    this.designation,
    this.companyName,
    this.avatarUrl,
    this.isLeader = false,
    this.city,
    this.businessCategory,
    this.businessSubCategory,
    this.level4Category,
    this.membershipStatus,
    this.lifeImpactedCount,
    this.isPro = false,
    this.isFollowing = false,
    this.isConnected = false,
    this.connectionStatus = 'none',
    this.isRequested = false,
    this.isBookmark = false,
    this.isOnline = false,
    this.p2pMeetingsCount = 0,
    this.businessDealsCount = 0,
    this.businessDealsGiven = 0,
    this.testimonialsCount = 0,
    this.testimonialsGiven = 0,
    this.referralsCount = 0,
    this.referralsGiven = 0,
    this.referralsAsks = 0,
    this.collaborationsCount = 0,
    this.getHelpCount = 0,
    this.badgesCount = 0,
  });

  String get effectiveName {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!.trim();
    }
    return name.isNotEmpty ? name : 'Peer';
  }

  String get effectiveRoleLabel {
    if (role == null || role!.isEmpty) return 'Member';
    final r = role!.toLowerCase().replaceAll('_', ' ');
    if (r == 'circle director') return 'Circle Director';
    if (r == 'industry director') return 'Industry Director';
    if (r == 'circle founder') return 'Circle Founder';
    return r.split(' ').map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '').join(' ');
  }

  String? get effectiveCategoryTag {
    if (level4Category != null && level4Category!.trim().isNotEmpty) {
      return level4Category!.trim();
    }
    if (businessSubCategory != null && businessSubCategory!.trim().isNotEmpty) {
      return businessSubCategory!.trim();
    }
    if (businessCategory != null && businessCategory!.trim().isNotEmpty) {
      return businessCategory!.trim();
    }
    return null;
  }

  PeerEntity toPeerEntity() {
    return PeerEntity(
      id: userId ?? id,
      displayName: effectiveName,
      profilePhotoUrl: avatarUrl,
      companyName: companyName,
      city: city,
      designation: designation,
      category: effectiveCategoryTag,
      lifeImpactedCount: lifeImpactedCount,
      isVerified: isLeader,
      isPro: isPro,
      isFollowing: isFollowing,
      isOnline: isOnline,
      connectionStatus: connectionStatus,
      isBookmarked: isBookmark,
    );
  }

  CircleMemberEntity copyWith({
    String? id,
    String? userId,
    String? name,
    String? displayName,
    String? role,
    String? designation,
    String? companyName,
    String? avatarUrl,
    bool? isLeader,
    String? city,
    String? businessCategory,
    String? businessSubCategory,
    String? level4Category,
    String? membershipStatus,
    int? lifeImpactedCount,
    bool? isPro,
    bool? isFollowing,
    bool? isConnected,
    String? connectionStatus,
    bool? isRequested,
    bool? isBookmark,
    bool? isOnline,
    int? p2pMeetingsCount,
    int? businessDealsCount,
    int? businessDealsGiven,
    int? testimonialsCount,
    int? testimonialsGiven,
    int? referralsCount,
    int? referralsGiven,
    int? referralsAsks,
    int? collaborationsCount,
    int? getHelpCount,
    int? badgesCount,
  }) {
    return CircleMemberEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      designation: designation ?? this.designation,
      companyName: companyName ?? this.companyName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isLeader: isLeader ?? this.isLeader,
      city: city ?? this.city,
      businessCategory: businessCategory ?? this.businessCategory,
      businessSubCategory: businessSubCategory ?? this.businessSubCategory,
      level4Category: level4Category ?? this.level4Category,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      lifeImpactedCount: lifeImpactedCount ?? this.lifeImpactedCount,
      isPro: isPro ?? this.isPro,
      isFollowing: isFollowing ?? this.isFollowing,
      isConnected: isConnected ?? this.isConnected,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      isRequested: isRequested ?? this.isRequested,
      isBookmark: isBookmark ?? this.isBookmark,
      isOnline: isOnline ?? this.isOnline,
      p2pMeetingsCount: p2pMeetingsCount ?? this.p2pMeetingsCount,
      businessDealsCount: businessDealsCount ?? this.businessDealsCount,
      businessDealsGiven: businessDealsGiven ?? this.businessDealsGiven,
      testimonialsCount: testimonialsCount ?? this.testimonialsCount,
      testimonialsGiven: testimonialsGiven ?? this.testimonialsGiven,
      referralsCount: referralsCount ?? this.referralsCount,
      referralsGiven: referralsGiven ?? this.referralsGiven,
      referralsAsks: referralsAsks ?? this.referralsAsks,
      collaborationsCount: collaborationsCount ?? this.collaborationsCount,
      getHelpCount: getHelpCount ?? this.getHelpCount,
      badgesCount: badgesCount ?? this.badgesCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        displayName,
        role,
        designation,
        companyName,
        avatarUrl,
        isLeader,
        city,
        businessCategory,
        businessSubCategory,
        level4Category,
        membershipStatus,
        lifeImpactedCount,
        isPro,
        isFollowing,
        isConnected,
        connectionStatus,
        isRequested,
        isBookmark,
        isOnline,
        p2pMeetingsCount,
        businessDealsCount,
        businessDealsGiven,
        testimonialsCount,
        testimonialsGiven,
        referralsCount,
        referralsGiven,
        referralsAsks,
        collaborationsCount,
        getHelpCount,
        badgesCount,
      ];
}

