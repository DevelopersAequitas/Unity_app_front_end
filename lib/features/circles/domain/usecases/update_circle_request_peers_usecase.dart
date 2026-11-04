import '../entities/user_circle_request_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class UpdateCircleRequestPeersUseCase {
  final UserCircleRequestsRepository repository;

  UpdateCircleRequestPeersUseCase(this.repository);

  Future<UserCircleRequestEntity> call(
    String id,
    List<RecommendedPeerEntity> peers,
  ) {
    return repository.updateRecommendedPeers(id, peers);
  }
}

