import '../entities/contact_invitation_entity.dart';
import '../repositories/referrals_repository.dart';

class GetContactInvitationHistoryUseCase {
  final ReferralsRepository repository;

  GetContactInvitationHistoryUseCase(this.repository);

  Future<ContactInvitationHistoryEntity> call({
    String? userId,
    String? status,
    String? search,
    int page = 1,
    int perPage = 20,
  }) {
    return repository.getContactInvitationHistory(
      userId: userId,
      status: status,
      search: search,
      page: page,
      perPage: perPage,
    );
  }
}
