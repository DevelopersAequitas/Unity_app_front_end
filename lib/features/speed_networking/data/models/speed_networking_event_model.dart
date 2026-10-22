class SpeedNetworkingEventModel {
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

  SpeedNetworkingEventModel({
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

  factory SpeedNetworkingEventModel.fromJson(Map<String, dynamic> json) {
    return SpeedNetworkingEventModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      bannerUrl: json['banner_url']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      roundDurationSeconds:
          _parseInt(json['round_duration_seconds']) ?? 180,
      breakDurationSeconds:
          _parseInt(json['break_duration_seconds']) ?? 20,
      totalRounds: _parseInt(json['total_rounds']) ?? 0,
      currentRound: _parseInt(json['current_round']) ?? 0,
      scheduledStartTime: json['scheduled_start_time']?.toString() ?? '',
      actualStartTime: json['actual_start_time']?.toString() ?? '',
      participantsCount: _parseInt(json['participants_count']) ?? 0,
      isRegistered: json['is_registered'] == true ||
          json['is_registered'] == 1 ||
          json['is_registered'] == '1',
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'banner_url': bannerUrl,
      'status': status,
      'round_duration_seconds': roundDurationSeconds,
      'break_duration_seconds': breakDurationSeconds,
      'total_rounds': totalRounds,
      'current_round': currentRound,
      'scheduled_start_time': scheduledStartTime,
      'actual_start_time': actualStartTime,
      'participants_count': participantsCount,
      'is_registered': isRegistered,
    };
  }
}
