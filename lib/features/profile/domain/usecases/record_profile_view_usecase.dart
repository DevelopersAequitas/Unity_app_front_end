import '../repositories/profile_repository.dart';

class RecordProfileViewUseCase {
  final ProfileRepository repository;

  RecordProfileViewUseCase(this.repository);

  Future<void> call(String viewedId) async {
    if (viewedId.trim().isEmpty) return;
    await repository.recordProfileView(viewedId);
  }
}
