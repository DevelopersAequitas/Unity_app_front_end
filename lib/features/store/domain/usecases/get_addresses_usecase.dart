import '../entities/store_address_entity.dart';
import '../repositories/store_repository.dart';

class GetAddressesUseCase {
  final StoreRepository repository;

  const GetAddressesUseCase(this.repository);

  Future<List<StoreAddressEntity>> call() async {
    return repository.getAddresses();
  }
}
