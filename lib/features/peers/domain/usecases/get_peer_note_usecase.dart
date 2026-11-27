import '../repositories/peers_repository.dart';

class GetPeerNoteUseCase {
  final PeersRepository repository;

  GetPeerNoteUseCase(this.repository);

  Future<String> call(String peerId) {
    return repository.getPeerNote(peerId);
  }
}
