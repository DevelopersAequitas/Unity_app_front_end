import '../entities/store_membership_entity.dart';
import '../repositories/store_repository.dart';

class RenewStoreMembershipUseCase {
  final StoreRepository repository;

  const RenewStoreMembershipUseCase(this.repository);

  Future<StoreMembershipRenewResultEntity> call(String planId, [int? coins]) => repository.renewMembershipWithCoins(planId, coins);
}
