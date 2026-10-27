import 'peer_profile_model.dart';

class SpeedNetworkingSummaryModel {
  final bool completed;
  final bool hasMetAllPeers;
  final String message;
  final int totalRounds;
  final int roundsCompleted;
  final int totalInteractionsCount;
  final List<PeerProfileModel> interactedPeers;

  SpeedNetworkingSummaryModel({
    required this.completed,
    required this.hasMetAllPeers,
    required this.message,
    required this.totalRounds,
    required this.roundsCompleted,
    required this.totalInteractionsCount,
    required this.interactedPeers,
  });

  factory SpeedNetworkingSummaryModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawPeers = data['interacted_peers'] ??
        data['peers_met'] ??
        json['interacted_peers'] ??
        json['peers_met'];

    final peersList = <PeerProfileModel>[];
    if (rawPeers is List) {
      for (final item in rawPeers) {
        if (item is Map<String, dynamic>) {
          peersList.add(PeerProfileModel.fromJson(item));
        }
      }
    }

    return SpeedNetworkingSummaryModel(
      completed: data['completed'] == true || json['completed'] == true,
      hasMetAllPeers: data['has_met_all_peers'] == true ||
          json['has_met_all_peers'] == true,
      message: (data['message'] ?? json['message'] ?? '').toString(),
      totalRounds: _parseInt(data['total_rounds']) ??
          _parseInt(json['total_rounds']) ??
          0,
      roundsCompleted: _parseInt(data['rounds_completed']) ??
          _parseInt(json['rounds_completed']) ??
          peersList.length,
      totalInteractionsCount: _parseInt(data['total_interactions_count']) ??
          _parseInt(json['total_interactions_count']) ??
          peersList.length,
      interactedPeers: peersList,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}
