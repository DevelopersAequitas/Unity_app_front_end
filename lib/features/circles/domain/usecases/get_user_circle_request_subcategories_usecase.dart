import '../entities/user_circle_request_subcategory_entity.dart';
import '../repositories/user_circle_requests_repository.dart';

class GetUserCircleRequestSubcategoriesUseCase {
  final UserCircleRequestsRepository repository;

  GetUserCircleRequestSubcategoriesUseCase(this.repository);

  Future<UserCircleRequestSubcategoriesResultEntity> call(
    int categoryId, {
    String? requestId,
    List<int>? takenIds,
  }) {
    return repository.getCategorySubcategories(
      categoryId,
      requestId: requestId,
      takenIds: takenIds,
    );
  }
}

