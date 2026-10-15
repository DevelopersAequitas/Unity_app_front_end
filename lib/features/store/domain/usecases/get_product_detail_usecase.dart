import '../entities/store_product_entity.dart';
import '../repositories/store_repository.dart';

class GetProductDetailUseCase {
  final StoreRepository repository;

  const GetProductDetailUseCase(this.repository);

  Future<StoreProductEntity> call(String id) =>
      repository.getProductDetail(id);
}
