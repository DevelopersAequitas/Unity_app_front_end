import '../entities/contact_invitation_entity.dart';
import '../repositories/referrals_repository.dart';

class SendContactInvitationsUseCase {
  final ReferralsRepository repository;

  SendContactInvitationsUseCase(this.repository);

  Future<ContactInvitationResultEntity> call({
    String? userId,
    required String invitationMessage,
    required List<Map<String, dynamic>> contacts,
    List<dynamic>? contactPostIds,
  }) {
    return repository.sendContactInvitations(
      userId: userId,
      invitationMessage: invitationMessage,
      contacts: contacts,
      contactPostIds: contactPostIds,
    );
  }
}
