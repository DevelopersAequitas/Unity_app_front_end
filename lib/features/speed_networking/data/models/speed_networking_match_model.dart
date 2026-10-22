import 'peer_profile_model.dart';

class SpeedNetworkingMatchModel {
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
  final PeerProfileModel? peer;

  SpeedNetworkingMatchModel({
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

  factory SpeedNetworkingMatchModel.fromJson(Map<String, dynamic> json) {
    return SpeedNetworkingMatchModel(
      eventId: json['event_id']?.toString() ?? '',
      title: json['title']?.toString() ??
          json['event_title']?.toString() ??
          '',
      currentRound: _parseInt(json['current_round']) ?? 0,
      totalRounds: _parseInt(json['total_rounds']) ?? 0,
      roundDurationSeconds:
          _parseInt(json['round_duration_seconds']) ?? 180,
      breakDurationSeconds:
          _parseInt(json['break_duration_seconds']) ?? 20,
      remainingSeconds: _parseInt(json['remaining_seconds']) ?? 0,
      channelId: json['channel_id']?.toString() ?? '',
      agoraToken: json['agora_token']?.toString() ?? '',
      isBreakRound: json['is_break_round'] == true,
      isWaiting: json['is_waiting'] == true,
      hasMetAllPeers: json['has_met_all_peers'] == true,
      completed: json['completed'] == true,
      message: json['message']?.toString(),
      peer: json['peer'] != null && json['peer'] is Map<String, dynamic>
          ? PeerProfileModel.fromJson(json['peer'] as Map<String, dynamic>)
          : null,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'event_id': eventId,
      'title': title,
      'current_round': currentRound,
      'total_rounds': totalRounds,
      'round_duration_seconds': roundDurationSeconds,
      'break_duration_seconds': breakDurationSeconds,
      'remaining_seconds': remainingSeconds,
      'channel_id': channelId,
      'agora_token': agoraToken,
      'is_break_round': isBreakRound,
      'is_waiting': isWaiting,
      'has_met_all_peers': hasMetAllPeers,
      'completed': completed,
      'message': message,
      'peer': peer?.toJson(),
    };
  }
}
