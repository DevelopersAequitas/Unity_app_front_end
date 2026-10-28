import 'package:equatable/equatable.dart';

class PeerProfileEntity extends Equatable {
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

  final String? creativeUrl;
  final String? p2pMeetingId;
  final bool p2pLogged;
  final int round;
  final int interactionDurationSeconds;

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
    this.creativeUrl,
    this.p2pMeetingId,
    this.p2pLogged = false,
    this.round = 1,
    this.interactionDurationSeconds = 0,
  });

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
    String? creativeUrl,
    String? p2pMeetingId,
    bool? p2pLogged,
    int? round,
    int? interactionDurationSeconds,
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
      creativeUrl: creativeUrl ?? this.creativeUrl,
      p2pMeetingId: p2pMeetingId ?? this.p2pMeetingId,
      p2pLogged: p2pLogged ?? this.p2pLogged,
      round: round ?? this.round,
      interactionDurationSeconds:
          interactionDurationSeconds ?? this.interactionDurationSeconds,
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
        creativeUrl,
        p2pMeetingId,
        p2pLogged,
        round,
        interactionDurationSeconds,
      ];
}
