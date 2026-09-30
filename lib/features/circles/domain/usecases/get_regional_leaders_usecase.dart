import '../entities/circle_leader_entity.dart';
import '../repositories/circles_repository.dart';

class GetRegionalLeadersUseCase {
  final CirclesRepository repository;

  const GetRegionalLeadersUseCase(this.repository);

  Future<List<CircleLeaderEntity>> call(String circleId) {
    return repository.getRegionalLeaders(circleId);
  }
}
