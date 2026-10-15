import '../entities/store_address_entity.dart';
import '../repositories/store_repository.dart';

class CreateAddressUseCase {
  final StoreRepository repository;

  const CreateAddressUseCase(this.repository);

  Future<StoreAddressEntity> call(StoreAddressEntity address) async {
    return repository.createAddress(address);
  }
}
