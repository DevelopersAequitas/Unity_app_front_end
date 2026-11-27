import '../repositories/peers_repository.dart';

class SavePeerNoteUseCase {
  final PeersRepository repository;

  SavePeerNoteUseCase(this.repository);

  Future<void> call(String peerId, String note) {
    return repository.savePeerNote(peerId, note);
  }
}
