import '../repositories/store_repository.dart';

class SendCheckoutOtpUseCase {
  final StoreRepository repository;

  const SendCheckoutOtpUseCase(this.repository);

  Future<Map<String, dynamic>> call(String quoteId) async {
    return repository.sendCheckoutOtp(quoteId);
  }
}
