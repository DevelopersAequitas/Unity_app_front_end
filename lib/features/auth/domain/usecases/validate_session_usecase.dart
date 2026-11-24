import '../repositories/auth_repository.dart';

class ValidateSessionUseCase {
  final AuthRepository _repository;

  const ValidateSessionUseCase(this._repository);

  Future<bool> call() => _repository.validateSession();
}
