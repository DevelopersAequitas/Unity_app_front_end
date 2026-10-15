import '../entities/store_membership_entity.dart';
import '../repositories/store_repository.dart';

class GetStoreMembershipQuoteUseCase {
  final StoreRepository repository;

  const GetStoreMembershipQuoteUseCase(this.repository);

  Future<StoreMembershipQuoteEntity> call(String planId) => repository.getMembershipQuote(planId);
}
