import '../entities/user_circle_request_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class SubmitUserCircleRequestUseCase {
  final UserCircleRequestsRepository repository;

  SubmitUserCircleRequestUseCase(this.repository);

  Future<UserCircleRequestEntity> call(Map<String, dynamic> payload) {
    return repository.submitRequest(payload);
  }
}

