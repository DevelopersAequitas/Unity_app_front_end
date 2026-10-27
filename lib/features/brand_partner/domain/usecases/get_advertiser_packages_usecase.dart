import '../entities/advertiser_package_entity.dart';
import '../repositories/brand_partner_repository.dart';

class GetAdvertiserPackagesUseCase {
  final BrandPartnerRepository repository;

  const GetAdvertiserPackagesUseCase(this.repository);

  Future<List<AdvertiserPackageEntity>> call() {
    return repository.getPackages();
  }
}
