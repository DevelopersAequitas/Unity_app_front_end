import '../entities/advertiser_dashboard_entity.dart';
import '../repositories/brand_partner_repository.dart';

class GetAdvertiserDashboardUseCase {
  final BrandPartnerRepository repository;

  const GetAdvertiserDashboardUseCase(this.repository);

  Future<AdvertiserDashboardEntity> call() {
    return repository.getDashboard();
  }
}
