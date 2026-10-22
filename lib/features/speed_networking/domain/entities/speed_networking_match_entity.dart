import 'package:equatable/equatable.dart';
import 'peer_profile_entity.dart';

class SpeedNetworkingMatchEntity extends Equatable {
  final String eventId;
  final String title;
  final int currentRound;
  final int totalRounds;
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int remainingSeconds;
  final String channelId;
  final String agoraToken;
  final bool isBreakRound;
  final bool isWaiting;
  final bool hasMetAllPeers;
  final bool completed;
  final String? message;
  final PeerProfileEntity? peer;

  const SpeedNetworkingMatchEntity({
    required this.eventId,
    required this.title,
    required this.currentRound,
    required this.totalRounds,
    required this.roundDurationSeconds,
    required this.breakDurationSeconds,
    required this.remainingSeconds,
    required this.channelId,
    required this.agoraToken,
    required this.isBreakRound,
    required this.isWaiting,
    required this.hasMetAllPeers,
    required this.completed,
    this.message,
    this.peer,
  });

  @override
  List<Object?> get props => [
        eventId,
        title,
        currentRound,
        totalRounds,
        roundDurationSeconds,
        breakDurationSeconds,
        remainingSeconds,
        channelId,
        agoraToken,
        isBreakRound,
        isWaiting,
        hasMetAllPeers,
        completed,
        message,
        peer,
      ];
}
