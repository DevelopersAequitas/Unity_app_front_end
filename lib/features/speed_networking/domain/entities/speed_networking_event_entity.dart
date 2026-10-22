import 'package:equatable/equatable.dart';

class SpeedNetworkingEventEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String bannerUrl;
  final String status;
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int totalRounds;
  final int currentRound;
  final String scheduledStartTime;
  final String actualStartTime;
  final int participantsCount;
  final bool isRegistered;

  const SpeedNetworkingEventEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.bannerUrl,
    required this.status,
    required this.roundDurationSeconds,
    required this.breakDurationSeconds,
    required this.totalRounds,
    required this.currentRound,
    required this.scheduledStartTime,
    required this.actualStartTime,
    required this.participantsCount,
    required this.isRegistered,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        bannerUrl,
        status,
        roundDurationSeconds,
        breakDurationSeconds,
        totalRounds,
        currentRound,
        scheduledStartTime,
        actualStartTime,
        participantsCount,
        isRegistered,
      ];
}
