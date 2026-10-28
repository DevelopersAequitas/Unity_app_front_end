import '../entities/brand_partner_entity.dart';
import '../repositories/home_repository.dart';

class GetBrandPartnerDetailUseCase {
  final HomeRepository repository;

  const GetBrandPartnerDetailUseCase(this.repository);

  Future<BrandPartnerEntity?> call(String partnerId) {
    return repository.getBrandPartnerDetail(partnerId);
  }
}
