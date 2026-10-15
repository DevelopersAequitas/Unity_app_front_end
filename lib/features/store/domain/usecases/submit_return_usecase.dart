import '../repositories/store_repository.dart';

class SubmitReturnUseCase {
  final StoreRepository repository;

  const SubmitReturnUseCase(this.repository);

  Future<bool> call(
    String id,
    String reason, {
    String? description,
    List<String>? photos,
    String? orderItemId,
  }) {
    return repository.submitReturn(
      id,
      reason,
      description: description,
      photos: photos,
      orderItemId: orderItemId,
    );
  }
}
