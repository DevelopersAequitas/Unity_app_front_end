import '../entities/store_home_data_entity.dart';
import '../repositories/store_repository.dart';

class GetStoreHomeDataUseCase {
  final StoreRepository repository;

  const GetStoreHomeDataUseCase(this.repository);

  Future<StoreHomeDataEntity> call() => repository.getStoreHomeData();
}
