import '../repositories/home_repository.dart';

class RecordBrandPartnerClickUseCase {
  final HomeRepository repository;

  const RecordBrandPartnerClickUseCase(this.repository);

  Future<void> call(String partnerId) {
    return repository.recordBrandPartnerClick(partnerId);
  }
}
