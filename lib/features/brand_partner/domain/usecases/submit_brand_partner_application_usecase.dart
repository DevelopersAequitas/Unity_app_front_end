import '../entities/brand_partner_application_entity.dart';
import '../repositories/brand_partner_repository.dart';

class SubmitBrandPartnerApplicationUseCase {
  final BrandPartnerRepository repository;

  const SubmitBrandPartnerApplicationUseCase(this.repository);

  Future<BrandPartnerApplicationEntity> call(
    Map<String, dynamic> data,
  ) {
    return repository.submitApplication(data);
  }
}
