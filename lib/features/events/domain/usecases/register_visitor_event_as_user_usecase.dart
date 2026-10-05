import '../entities/event_registration_entity.dart';
import '../repositories/events_repository.dart';

class RegisterVisitorEventAsUserUseCase {
  final EventsRepository repository;

  const RegisterVisitorEventAsUserUseCase(this.repository);

  Future<EventRegistrationEntity> call({
    required String eventId,
    required String occurrenceId,
    String? couponCode,
  }) {
    return repository.registerVisitorEventAsUser(
      eventId: eventId,
      occurrenceId: occurrenceId,
      couponCode: couponCode,
    );
  }
}
