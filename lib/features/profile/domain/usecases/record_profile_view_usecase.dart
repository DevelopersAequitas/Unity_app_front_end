import '../repositories/profile_repository.dart';

class RecordProfileViewUseCase {
  final ProfileRepository repository;

  RecordProfileViewUseCase(this.repository);

  Future<void> call(String viewedId) async {
    if (viewedId.trim().isEmpty) return;
    try {
      await repository.recordProfileView(viewedId);
    } catch (_) {}
  }
}
