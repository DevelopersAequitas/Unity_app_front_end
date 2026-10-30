import '../../domain/entities/deactivated_post_entity.dart';
import '../../domain/repositories/deactivated_posts_repository.dart';
import '../datasources/deactivated_posts_remote_datasource.dart';

class DeactivatedPostsRepositoryImpl implements DeactivatedPostsRepository {
  final DeactivatedPostsRemoteDataSource remoteDataSource;

  DeactivatedPostsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<DeactivatedPostEntity> items, DeactivatedPostsPaginationEntity pagination})>
      getDeactivatedPosts({int page = 1, int perPage = 15}) async {
    final response = await remoteDataSource.getDeactivatedPosts(
      page: page,
      perPage: perPage,
    );
    return (items: response.items, pagination: response.pagination);
  }
}

