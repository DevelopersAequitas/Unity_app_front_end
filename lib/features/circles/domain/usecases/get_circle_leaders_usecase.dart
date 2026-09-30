import '../entities/circle_leader_entity.dart';
import '../repositories/circles_repository.dart';

class GetCircleLeadersUseCase {
  final CirclesRepository repository;

  const GetCircleLeadersUseCase(this.repository);

  Future<List<CircleLeaderEntity>> call(String circleId) {
    return repository.getCircleLeaders(circleId);
  }
}
