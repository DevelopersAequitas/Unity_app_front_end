import '../entities/user_circle_request_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class GetUserCircleRequestDetailUseCase {
  final UserCircleRequestsRepository repository;

  GetUserCircleRequestDetailUseCase(this.repository);

  Future<UserCircleRequestEntity> call(String id) {
    return repository.getRequestDetail(id);
  }
}

