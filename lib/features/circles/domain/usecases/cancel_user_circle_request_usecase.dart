import '../repositories/user_circle_requests_repository.dart';

class CancelUserCircleRequestUseCase {
  final UserCircleRequestsRepository repository;

  CancelUserCircleRequestUseCase(this.repository);

  Future<void> call(String id) {
    return repository.cancelRequest(id);
  }
}

