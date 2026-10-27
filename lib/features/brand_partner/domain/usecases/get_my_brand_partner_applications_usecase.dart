import '../entities/brand_partner_application_entity.dart';
import '../repositories/brand_partner_repository.dart';

class GetMyBrandPartnerApplicationsUseCase {
  final BrandPartnerRepository repository;

  GetMyBrandPartnerApplicationsUseCase(this.repository);

  Future<List<BrandPartnerApplicationEntity>> call() {
    return repository.getMyApplications();
  }
}
