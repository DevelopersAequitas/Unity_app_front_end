import '../entities/user_circle_request_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class CheckCircleRequestPeerUseCase {
  final UserCircleRequestsRepository repository;

  CheckCircleRequestPeerUseCase(this.repository);

  Future<PeerCheckEntity> call(String phone) {
    return repository.checkPeer(phone);
  }
}

