import '../entities/brand_partner_application_entity.dart';
import '../repositories/brand_partner_repository.dart';

class VerifyBrandPartnerEmailUseCase {
  final BrandPartnerRepository repository;

  const VerifyBrandPartnerEmailUseCase(this.repository);

  Future<BrandPartnerApplicationEntity> call({
    required String applicationId,
    required String code,
  }) {
    return repository.verifyEmail(
      applicationId: applicationId,
      code: code,
    );
  }
}
