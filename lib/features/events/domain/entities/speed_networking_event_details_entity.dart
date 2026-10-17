import 'package:equatable/equatable.dart';

class SpeedNetworkingEventDetailsEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String? bannerUrl;
  final String status; // 'scheduled', 'lobby_open', 'in_progress', 'completed'
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int totalRounds;
  final int currentRound;
  final DateTime? scheduledStartTime;

  const SpeedNetworkingEventDetailsEntity({
    required this.id,
    required this.title,
    this.description,
    this.bannerUrl,
    required this.status,
    required this.roundDurationSeconds,
    required this.breakDurationSeconds,
    required this.totalRounds,
    required this.currentRound,
    this.scheduledStartTime,
  });

  bool get isLive => status == 'in_progress' || status == 'lobby_open';
  bool get isScheduled => status == 'scheduled';
  bool get isCompleted => status == 'completed';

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
      ];
}
