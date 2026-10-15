import '../entities/store_category_entity.dart';
import '../repositories/store_repository.dart';

class GetStoreCategoriesUseCase {
  final StoreRepository repository;

  const GetStoreCategoriesUseCase(this.repository);

  Future<List<StoreCategoryEntity>> call() =>
      repository.getCategories();
}
