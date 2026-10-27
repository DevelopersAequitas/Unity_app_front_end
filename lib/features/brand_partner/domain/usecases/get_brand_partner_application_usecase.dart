import '../entities/brand_partner_application_entity.dart';
import '../repositories/brand_partner_repository.dart';

class GetBrandPartnerApplicationUseCase {
  final BrandPartnerRepository repository;

  GetBrandPartnerApplicationUseCase(this.repository);

  Future<BrandPartnerApplicationEntity> call(String applicationId) {
    return repository.getApplication(applicationId);
  }
}
