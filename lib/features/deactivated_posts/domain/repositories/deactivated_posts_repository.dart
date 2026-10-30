import '../entities/deactivated_post_entity.dart';

abstract class DeactivatedPostsRepository {
  Future<({List<DeactivatedPostEntity> items, DeactivatedPostsPaginationEntity pagination})>
      getDeactivatedPosts({int page = 1, int perPage = 15});
}

