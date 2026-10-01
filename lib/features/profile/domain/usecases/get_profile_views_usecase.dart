import '../entities/profile_views_result_entity.dart';
import '../repositories/profile_repository.dart';

class GetProfileViewsUseCase {
  final ProfileRepository repository;

  GetProfileViewsUseCase(this.repository);

  Future<ProfileViewsResultEntity> call({
    int page = 1,
    int perPage = 20,
  }) async {
    return await repository.getProfileViews(
      page: page,
      perPage: perPage,
    );
  }
}
