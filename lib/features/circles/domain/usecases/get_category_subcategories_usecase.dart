import '../entities/circle_subcategories_result.dart';
import '../repositories/circles_repository.dart';

class GetCategorySubcategoriesUseCase {
  final CirclesRepository repository;

  const GetCategorySubcategoriesUseCase(this.repository);

  Future<CircleSubcategoriesResult> call(
    String categoryId, {
    int page = 1,
    int perPage = 30,
    String? search,
  }) {
    return repository.getCategorySubcategories(
      categoryId,
      page: page,
      perPage: perPage,
      search: search,
    );
  }
}
