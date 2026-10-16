import '../../../milestones/domain/entities/milestone_entity.dart';
import '../repositories/peers_repository.dart';

class GetPeerBadgesUseCase {
  final PeersRepository repository;

  const GetPeerBadgesUseCase(this.repository);

  Future<List<BadgeDetailEntity>> call(String peerId) =>
      repository.getPeerBadges(peerId);
}
