import '../entities/contact_invitation_entity.dart';
import '../repositories/referrals_repository.dart';

class GetContactInvitationStatsUseCase {
  final ReferralsRepository repository;

  GetContactInvitationStatsUseCase(this.repository);

  Future<ContactInvitationStatsEntity> call({
    required String userId,
  }) {
    return repository.getContactInvitationStats(
      userId: userId,
    );
  }
}
