import '../entities/circle_join_request_entity.dart';
import '../repositories/circles_repository.dart';

class SubmitCircleJoinUseCase {
  final CirclesRepository repository;

  const SubmitCircleJoinUseCase(this.repository);

  Future<CircleJoinRequestEntity> call({
    required String reason,
    dynamic categoryId,
    dynamic level4CategoryId,
    bool isOtherCategory = false,
    String? customCategoryName,
  }) {
    return repository.submitJoinRequest(
      reason: reason,
      categoryId: categoryId,
      level4CategoryId: level4CategoryId,
      isOtherCategory: isOtherCategory,
      customCategoryName: customCategoryName,
    );
  }
}
