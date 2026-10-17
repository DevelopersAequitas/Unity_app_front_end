import 'package:equatable/equatable.dart';

class SpeedNetworkingPeerEntity extends Equatable {
  final String id;
  final String name;
  final String? designation;
  final String? company;
  final String? avatarUrl;
  final String? city;

  const SpeedNetworkingPeerEntity({
    required this.id,
    required this.name,
    this.designation,
    this.company,
    this.avatarUrl,
    this.city,
  });

  @override
  List<Object?> get props => [id, name, designation, company, avatarUrl, city];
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
  final SpeedNetworkingPeerEntity? peer;
  final int? remainingSeconds;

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
    this.peer,
    this.remainingSeconds,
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
        peer,
        remainingSeconds,
      ];
}
