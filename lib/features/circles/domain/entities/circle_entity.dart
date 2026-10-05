import 'package:equatable/equatable.dart';
import 'circle_leader_entity.dart';
import 'circle_meeting_entity.dart';

class CircleEntity extends Equatable {
  final String id;
  final String name;
  final String? slug;
  final String? circleKey;
  final String? category;
  final String? city;
  final String? state;
  final String? country;
  final String? description;
  final String membershipStatus; // 'Active', 'Pending', etc.
  final int membersCount;
  final int peersCount;
  final String meetingFrequency;
  final String meetingMode;
  final CircleMeetingEntity? nextMeeting;
  final String? rank; // 'Gold', 'Silver', 'Bronze', 'New'
  final String? stage; // 'Pre-Launch Circle', 'Active'
  final String? logoUrl;
  final String? coverImageUrl;
  final List<String> memberAvatars;
  final List<CircleLeaderEntity> circleLeaders;
  final List<CircleLeaderEntity> regionalLeaders;
  final List<CircleLeaderEntity> leadership;
  final List<String> focusAreas;
  final String? type;
  final int p2pMeetingsCount;
  final int businessDealsGiven;
  final int testimonialsGiven;
  final int collaborationsCount;
  final int getHelpCount;
  final int referralsAsksCount;
  final int referralsGivenCount;
  final int badgesCount;
  final int lifeImpactedCount;

  const CircleEntity({
    required this.id,
    required this.name,
    this.slug,
    this.circleKey,
    this.category,
    this.city,
    this.state,
    this.country,
    this.description,
    this.membershipStatus = 'Active',
    this.membersCount = 0,
    this.peersCount = 0,
    this.meetingFrequency = 'Monthly',
    this.meetingMode = 'Offline',
    this.nextMeeting,
    this.rank,
    this.stage,
    this.logoUrl,
    this.coverImageUrl,
    this.memberAvatars = const [],
    this.circleLeaders = const [],
    this.regionalLeaders = const [],
    this.leadership = const [],
    this.focusAreas = const [],
    this.type,
    this.p2pMeetingsCount = 0,
    this.businessDealsGiven = 0,
    this.testimonialsGiven = 0,
    this.collaborationsCount = 0,
    this.getHelpCount = 0,
    this.referralsAsksCount = 0,
    this.referralsGivenCount = 0,
    this.badgesCount = 0,
    this.lifeImpactedCount = 0,
  });

  List<CircleLeaderEntity> get allLeaders =>
      circleLeaders.isNotEmpty || regionalLeaders.isNotEmpty
          ? [...circleLeaders, ...regionalLeaders]
          : leadership;

  bool isUserLeader(
    String? userId, {
    List<dynamic>? memberships,
    bool isGlobalAdmin = false,
    List<String?>? userIds,
  }) {
    if (isGlobalAdmin) return true;

    final validIds = <String>{
      if (userId != null && userId.trim().isNotEmpty)
        userId.trim().toLowerCase(),
      if (userIds != null)
        ...userIds
            .where((id) => id != null && id.trim().isNotEmpty)
            .map((id) => id!.trim().toLowerCase()),
    };

    // 1. Check circleMemberships from profile FOR THIS SPECIFIC CIRCLE
    if (memberships != null) {
      for (final m in memberships) {
        final cId =
            (m is Map ? m['circle_id'] : m.circleId)?.toString().trim() ?? '';
        final cSlug =
            (m is Map ? m['circle_slug'] : m.circleSlug)?.toString().trim() ?? '';

        final isThisCircle = (cId.isNotEmpty && cId == id) ||
            (cSlug.isNotEmpty && slug != null && cSlug == slug);

        if (isThisCircle) {
          final role = (m is Map
                  ? (m['member_role'] ?? m['role'] ?? m['leader_role'])
                  : ((m as dynamic).memberRole ?? (m as dynamic).role))
              ?.toString()
              .trim()
              .toLowerCase() ??
              '';
          const nonLeaderRoles = {'member', 'user', 'none', '', 'guest'};
          if (role.isNotEmpty && !nonLeaderRoles.contains(role)) {
            return true;
          }
        }
      }
    }

    if (validIds.isEmpty) return false;

    // 2. Check allLeaders in circle entity FOR THIS SPECIFIC CIRCLE
    return allLeaders.any((leader) {
      final leaderUserId = (leader.userId ?? leader.id).trim().toLowerCase();
      if (validIds.contains(leaderUserId)) {
        final role = (leader.roleName ?? leader.role).trim().toLowerCase();
        const validRoles = [
          'founder',
          'director',
          'chair',
          'vice_chair',
          'vice chair',
          'vice-chair',
          'secretary',
          'admin',
          'global_admin',
          'global admin',
          'super_admin',
          'superadmin',
          'president',
          'leader',
          'coordinator',
          'officer',
          'ded',
          'eed',
          'id',
          'committee_leader',
        ];
        return validRoles.any((r) => role.contains(r)) || leader.isAssigned;
      }
      return false;
    });
  }

  String get formattedLocation {
    final parts = [
      if (city != null && city!.trim().isNotEmpty) city!.trim(),
      if (state != null && state!.trim().isNotEmpty) state!.trim(),
    ];
    return parts.isNotEmpty ? parts.join(', ') : (country ?? '');
  }

  bool get isActiveMembership =>
      membershipStatus.toLowerCase() == 'active' ||
      membershipStatus.toLowerCase() == 'approved';

  bool get isPendingMembership =>
      membershipStatus.toLowerCase() == 'pending' ||
      membershipStatus.toLowerCase() == 'requested';

  @override
  List<Object?> get props => [
        id,
        name,
        slug,
        circleKey,
        category,
        city,
        state,
        country,
        description,
        membershipStatus,
        membersCount,
        peersCount,
        meetingFrequency,
        meetingMode,
        nextMeeting,
        rank,
        stage,
        logoUrl,
        coverImageUrl,
        memberAvatars,
        circleLeaders,
        regionalLeaders,
        leadership,
        focusAreas,
        type,
        p2pMeetingsCount,
        businessDealsGiven,
        testimonialsGiven,
        collaborationsCount,
        getHelpCount,
        referralsAsksCount,
        referralsGivenCount,
        badgesCount,
        lifeImpactedCount,
      ];
}
