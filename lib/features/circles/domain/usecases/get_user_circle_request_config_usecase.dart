import '../entities/user_circle_request_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class GetUserCircleRequestConfigUseCase {
  final UserCircleRequestsRepository repository;

  GetUserCircleRequestConfigUseCase(this.repository);

  Future<UserCircleRequestConfigEntity> call() {
    return repository.getConfig();
  }
}

