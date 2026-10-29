import '../repositories/home_repository.dart';

class RecordBrandPartnerViewUseCase {
  final HomeRepository repository;

  const RecordBrandPartnerViewUseCase(this.repository);

  Future<void> call(String partnerId) {
    return repository.recordBrandPartnerView(partnerId);
  }
}
