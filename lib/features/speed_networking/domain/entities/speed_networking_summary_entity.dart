import 'package:equatable/equatable.dart';
import 'peer_profile_entity.dart';

class SpeedNetworkingSummaryEntity extends Equatable {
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
  final List<PeerProfileEntity> interactedPeers;

  const SpeedNetworkingSummaryEntity({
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

  @override
  List<Object?> get props => [
        completed,
        hasMetAllPeers,
        message,
        totalRounds,
        roundsCompleted,
        totalInteractionsCount,
        qualifyingPeersCount,
        lifeImpactEarned,
        coinsEarned,
        peersMetCount,
        interactedPeers,
      ];
}
