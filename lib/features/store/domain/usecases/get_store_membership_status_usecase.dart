import '../entities/store_membership_entity.dart';
import '../repositories/store_repository.dart';

class GetStoreMembershipStatusUseCase {
  final StoreRepository repository;

  const GetStoreMembershipStatusUseCase(this.repository);

  Future<StoreMembershipStatusEntity> call() => repository.getMembershipStatus();
}
