import '../entities/deactivated_post_entity.dart';
import '../repositories/deactivated_posts_repository.dart';

class GetDeactivatedPostsUseCase {
  final DeactivatedPostsRepository repository;

  GetDeactivatedPostsUseCase({required this.repository});

  Future<({List<DeactivatedPostEntity> items, DeactivatedPostsPaginationEntity pagination})>
      call({int page = 1, int perPage = 15}) {
    return repository.getDeactivatedPosts(page: page, perPage: perPage);
  }
}

