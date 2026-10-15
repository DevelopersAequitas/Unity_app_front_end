import '../repositories/store_repository.dart';

class VerifyCheckoutOtpUseCase {
  final StoreRepository repository;

  const VerifyCheckoutOtpUseCase(this.repository);

  Future<String> call(String challengeId, String otp) async {
    return repository.verifyCheckoutOtp(challengeId, otp);
  }
}
