import '../entities/brand_partner_asset_entity.dart';
import '../repositories/brand_partner_repository.dart';

class UploadBrandPartnerAssetUseCase {
  final BrandPartnerRepository repository;

  const UploadBrandPartnerAssetUseCase(this.repository);

  Future<BrandPartnerAssetEntity> call({
    required String applicationId,
    required String assetType,
    required String filePath,
  }) {
    return repository.uploadAsset(
      applicationId: applicationId,
      assetType: assetType,
      filePath: filePath,
    );
  }
}
