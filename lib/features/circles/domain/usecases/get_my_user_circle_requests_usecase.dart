import '../entities/user_circle_request_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class GetMyUserCircleRequestsUseCase {
  final UserCircleRequestsRepository repository;

  GetMyUserCircleRequestsUseCase(this.repository);

  Future<List<UserCircleRequestEntity>> call() {
    return repository.getMyRequests();
  }
}

