import '../entities/follower_entity.dart';
import '../repositories/profile_repository.dart';

class GetFollowersUseCase {
  final ProfileRepository repository;

  GetFollowersUseCase(this.repository);

  Future<List<FollowerEntity>> call({
    String? userId,
    int page = 1,
    String? search,
  }) {
    return repository.getFollowers(
      userId: userId,
      page: page,
      search: search,
    );
  }
}
