import '../entities/store_wallet_entity.dart';
import '../repositories/store_repository.dart';

class GetStoreWalletUseCase {
  final StoreRepository repository;

  const GetStoreWalletUseCase(this.repository);

  Future<StoreWalletEntity> call() => repository.getWalletBalance();
}
