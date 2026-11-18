import 'package:equatable/equatable.dart';
import '../../../profile/domain/entities/profile_entity.dart';

class PeerProfileEntity extends Equatable {
  static const int minQualifyingCallSeconds = 120;

  final String id;
  final String name;
  final String designation;
  final String company;
  final String avatarUrl;
  final String city;
  final String bio;
  final String industry;
  final List<String> skills;
  final String connectionStatus;
  final int impactScore;

  final String? creativeUrl;
  final String? p2pMeetingId;
  final bool p2pLogged;
  final int round;
  final int interactionDurationSeconds;
  final String? meetingNotes;
  final bool isFollowing;

  const PeerProfileEntity({
    required this.id,
    required this.name,
    required this.designation,
    required this.company,
    required this.avatarUrl,
    required this.city,
    required this.bio,
    required this.industry,
    required this.skills,
    required this.connectionStatus,
    this.impactScore = 0,
    this.creativeUrl,
    this.p2pMeetingId,
    this.p2pLogged = false,
    this.round = 1,
    this.interactionDurationSeconds = 0,
    this.meetingNotes,
    this.isFollowing = false,
  });

  bool get isQualifiedForRewards => interactionDurationSeconds > 0
      ? interactionDurationSeconds >= minQualifyingCallSeconds
      : true;

  PeerProfileEntity mergeWithMemberProfile(ProfileEntity profile) {
    final resolvedCity = city.trim().isNotEmpty
        ? city
        : (profile.city?.name.trim().isNotEmpty == true
            ? profile.city!.name.trim()
            : (profile.businessCity?.trim() ?? ''));
    final resolvedDesignation = designation.trim().isNotEmpty
        ? designation
        : (profile.designation?.trim() ?? '');
    final resolvedCompany = company.trim().isNotEmpty
        ? company
        : (profile.companyName?.trim() ?? '');
    final resolvedIndustry = industry.trim().isNotEmpty
        ? industry
        : ([
              profile.businessCategory,
              profile.mainBusinessCategory,
              profile.businessSubCategory,
              if (profile.categories.isNotEmpty)
                profile.categories.first.level2 ??
                    profile.categories.first.level1 ??
                    profile.categories.first.fullCategoryPath,
              if (profile.industryTags.isNotEmpty) profile.industryTags.first,
            ].firstWhere(
              (e) => e != null && e.trim().isNotEmpty,
              orElse: () => '',
            ) ??
            '')
            .trim();
    return copyWith(
      city: resolvedCity,
      designation: resolvedDesignation,
      company: resolvedCompany,
      industry: resolvedIndustry,
      impactScore:
          profile.lifeImpactedCount > 0 ? profile.lifeImpactedCount : impactScore,
    );
  }

  PeerProfileEntity copyWith({
    String? id,
    String? name,
    String? designation,
    String? company,
    String? avatarUrl,
    String? city,
    String? bio,
    String? industry,
    List<String>? skills,
    String? connectionStatus,
    int? impactScore,
    String? creativeUrl,
    String? p2pMeetingId,
    bool? p2pLogged,
    int? round,
    int? interactionDurationSeconds,
    String? meetingNotes,
    bool? isFollowing,
  }) {
    return PeerProfileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      designation: designation ?? this.designation,
      company: company ?? this.company,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      industry: industry ?? this.industry,
      skills: skills ?? this.skills,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      impactScore: impactScore ?? this.impactScore,
      creativeUrl: creativeUrl ?? this.creativeUrl,
      p2pMeetingId: p2pMeetingId ?? this.p2pMeetingId,
      p2pLogged: p2pLogged ?? this.p2pLogged,
      round: round ?? this.round,
      interactionDurationSeconds:
          interactionDurationSeconds ?? this.interactionDurationSeconds,
      meetingNotes: meetingNotes ?? this.meetingNotes,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        designation,
        company,
        avatarUrl,
        city,
        bio,
        industry,
        skills,
        connectionStatus,
        impactScore,
        creativeUrl,
        p2pMeetingId,
        p2pLogged,
        round,
        interactionDurationSeconds,
        meetingNotes,
        isFollowing,
      ];
}
