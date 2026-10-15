import '../entities/store_product_entity.dart';
import '../repositories/store_repository.dart';

class GetProductsUseCase {
  final StoreRepository repository;

  const GetProductsUseCase(this.repository);

  Future<List<StoreProductEntity>> call({
    String? categoryId,
    String? type,
    int? minCoins,
    int? maxCoins,
    String? sort,
    String? query,
    int page = 1,
    int perPage = 20,
  }) {
    return repository.getProducts(
      categoryId: categoryId,
      type: type,
      minCoins: minCoins,
      maxCoins: maxCoins,
      sort: sort,
      query: query,
      page: page,
      perPage: perPage,
    );
  }
}
