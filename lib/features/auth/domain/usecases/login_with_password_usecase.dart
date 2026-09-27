import '../entities/auth_token_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginWithPasswordUseCase {
  final AuthRepository _repository;

  const LoginWithPasswordUseCase(this._repository);

  Future<({UserEntity user, AuthTokenEntity token})> call({
    required String email,
    required String password,
    String? deviceName,
  }) {
    return _repository.loginWithPassword(
      email: email,
      password: password,
      deviceName: deviceName,
    );
  }
}
