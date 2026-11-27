import 'peer_profile_model.dart';

class SpeedNetworkingSummaryModel {
  final bool completed;
  final bool hasMetAllPeers;
  final String message;
  final int totalRounds;
  final int roundsCompleted;
  final int totalInteractionsCount;
  final int? qualifyingPeersCount;
  final int? lifeImpactEarned;
  final int? coinsEarned;
  final int? peersMetCount;
  final List<PeerProfileModel> interactedPeers;

  SpeedNetworkingSummaryModel({
    required this.completed,
    required this.hasMetAllPeers,
    required this.message,
    required this.totalRounds,
    required this.roundsCompleted,
    required this.totalInteractionsCount,
    this.qualifyingPeersCount,
    this.lifeImpactEarned,
    this.coinsEarned,
    this.peersMetCount,
    required this.interactedPeers,
  });

  factory SpeedNetworkingSummaryModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final rawPeers = data['interacted_peers'] ??
        data['peers_met'] ??
        json['interacted_peers'] ??
        json['peers_met'];

    final peersList = <PeerProfileModel>[];
    if (rawPeers is List) {
      for (final item in rawPeers) {
        if (item is Map) {
          peersList.add(
            PeerProfileModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final lifeImpactMap = data['life_impact'] is Map
        ? data['life_impact'] as Map
        : (json['life_impact'] is Map ? json['life_impact'] as Map : null);
    final coinsMap = data['coins'] is Map
        ? data['coins'] as Map
        : (json['coins'] is Map ? json['coins'] as Map : null);

    final qualifyingPeersCount = _parseInt(data['qualifying_peers_count']) ??
        _parseInt(json['qualifying_peers_count']);
    final lifeImpactEarned = _parseInt(data['life_impact_earned']) ??
        _parseInt(data['impact_score_earned']) ??
        _parseInt(data['impact_earned']) ??
        _parseInt(data['impact_points_earned']) ??
        _parseInt(data['earned_impact']) ??
        _parseInt(lifeImpactMap?['earned']) ??
        _parseInt(lifeImpactMap?['impact_score_earned']) ??
        _parseInt(json['life_impact_earned']);
    final coinsEarned = _parseInt(data['coins_earned']) ??
        _parseInt(coinsMap?['earned']) ??
        _parseInt(json['coins_earned']);
    final peersMetCount =
        _parseInt(data['peers_met_count']) ?? _parseInt(json['peers_met_count']);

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
      qualifyingPeersCount: qualifyingPeersCount,
      lifeImpactEarned: lifeImpactEarned,
      coinsEarned: coinsEarned,
      peersMetCount: peersMetCount,
      interactedPeers: peersList,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
