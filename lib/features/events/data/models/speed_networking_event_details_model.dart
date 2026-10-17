import '../../domain/entities/speed_networking_event_details_entity.dart';

class SpeedNetworkingEventDetailsModel {
  final String id;
  final String title;
  final String? description;
  final String? bannerUrl;
  final String status;
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int totalRounds;
  final int currentRound;
  final DateTime? scheduledStartTime;

  const SpeedNetworkingEventDetailsModel({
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

  factory SpeedNetworkingEventDetailsModel.fromJson(Map<String, dynamic> json) {
    return SpeedNetworkingEventDetailsModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Speed Networking',
      description: json['description']?.toString(),
      bannerUrl: json['banner_url']?.toString(),
      status: json['status']?.toString() ?? 'draft',
      roundDurationSeconds: json['round_duration_seconds'] as int? ?? 300,
      breakDurationSeconds: json['break_duration_seconds'] as int? ?? 20,
      totalRounds: json['total_rounds'] as int? ?? 5,
      currentRound: json['current_round'] as int? ?? 0,
      scheduledStartTime: json['scheduled_start_time'] != null
          ? DateTime.tryParse(json['scheduled_start_time'].toString())
          : null,
    );
  }

  SpeedNetworkingEventDetailsEntity toEntity() {
    return SpeedNetworkingEventDetailsEntity(
      id: id,
      title: title,
      description: description,
      bannerUrl: bannerUrl,
      status: status,
      roundDurationSeconds: roundDurationSeconds,
      breakDurationSeconds: breakDurationSeconds,
      totalRounds: totalRounds,
      currentRound: currentRound,
      scheduledStartTime: scheduledStartTime,
    );
  }
}

