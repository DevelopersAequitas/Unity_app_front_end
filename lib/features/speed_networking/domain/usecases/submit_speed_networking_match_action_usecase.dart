import '../entities/speed_networking_match_entity.dart';
import '../repositories/speed_networking_repository.dart';

class SubmitSpeedNetworkingMatchActionUseCase {
  final SpeedNetworkingRepository repository;

  SubmitSpeedNetworkingMatchActionUseCase(this.repository);

  Future<SpeedNetworkingMatchEntity?> call({
    required String eventId,
    required String action,
    required String peerId,
    String? channelId,
    String? matchId,
    String? reason,
    String? idempotencyKey,
  }) {
    return repository.submitMatchAction(
      eventId: eventId,
      action: action,
      peerId: peerId,
      channelId: channelId,
      matchId: matchId,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
  }
}
