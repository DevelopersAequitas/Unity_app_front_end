import '../entities/store_membership_entity.dart';
import '../repositories/store_repository.dart';

class GetStoreMembershipPlansUseCase {
  final StoreRepository repository;

  const GetStoreMembershipPlansUseCase(this.repository);

  Future<List<StoreMembershipPlanEntity>> call() => repository.getMembershipPlans();
}
