import 'package:equatable/equatable.dart';

class SpeedNetworkingPeerEntity extends Equatable {
  final String id;
  final String name;
  final String? designation;
  final String? company;
  final String? avatarUrl;
  final String? city;
  final String? bio;
  final String? industry;
  final List<String> skills;
  final String? connectionStatus;

  const SpeedNetworkingPeerEntity({
    required this.id,
    required this.name,
    this.designation,
    this.company,
    this.avatarUrl,
    this.city,
    this.bio,
    this.industry,
    this.skills = const [],
    this.connectionStatus,
  });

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
      ];
}

class SpeedNetworkingMatchEntity extends Equatable {
  final String eventId;
  final String eventTitle;
  final int roundDurationSeconds;
  final int currentRound;
  final int totalRounds;
  final String channelId;
  final String token;
  final String? agoraAppId;
  final bool isBreakRound;
  final bool hasMetAllPeers;
  final String? message;
  final SpeedNetworkingPeerEntity? peer;
  final int? remainingSeconds;
  final String eventStatus;
  final String roundPhase;
  final int activeAttendeesCount;
  final int breakDurationSeconds;

  const SpeedNetworkingMatchEntity({
    required this.eventId,
    required this.eventTitle,
    required this.roundDurationSeconds,
    required this.currentRound,
    required this.totalRounds,
    required this.channelId,
    required this.token,
    this.agoraAppId,
    this.isBreakRound = false,
    this.hasMetAllPeers = false,
    this.message,
    this.peer,
    this.remainingSeconds,
    this.eventStatus = 'in_progress',
    this.roundPhase = 'round',
    this.activeAttendeesCount = 0,
    this.breakDurationSeconds = 15,
  });

  @override
  List<Object?> get props => [
        eventId,
        eventTitle,
        roundDurationSeconds,
        currentRound,
        totalRounds,
        channelId,
        token,
        agoraAppId,
        isBreakRound,
        hasMetAllPeers,
        message,
        peer,
        remainingSeconds,
        eventStatus,
        roundPhase,
        activeAttendeesCount,
        breakDurationSeconds,
      ];
}
