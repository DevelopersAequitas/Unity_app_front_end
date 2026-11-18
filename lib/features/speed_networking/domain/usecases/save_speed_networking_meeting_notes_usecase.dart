import '../repositories/speed_networking_repository.dart';

class SaveSpeedNetworkingMeetingNotesUseCase {
  final SpeedNetworkingRepository repository;

  SaveSpeedNetworkingMeetingNotesUseCase(this.repository);

  Future<void> call({
    required String eventId,
    required String peerId,
    required String notes,
    String? p2pMeetingId,
  }) {
    return repository.saveMeetingNotes(
      eventId: eventId,
      peerId: peerId,
      notes: notes,
      p2pMeetingId: p2pMeetingId,
    );
  }
}
