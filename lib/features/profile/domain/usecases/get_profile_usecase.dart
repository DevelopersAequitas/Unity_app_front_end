import '../entities/profile_entity.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase {
  final ProfileRepository repository;

  GetProfileUseCase(this.repository);

  Future<ProfileEntity> call({bool forceRefresh = false}) {
    return repository.getProfile(forceRefresh: forceRefresh);
  }

  Future<void> saveLocally(ProfileEntity profile) {
    return repository.saveProfileLocally(profile);
  }
}
