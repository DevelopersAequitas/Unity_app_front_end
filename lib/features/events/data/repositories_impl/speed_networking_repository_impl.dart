import '../../domain/entities/speed_networking_event_details_entity.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/repositories/speed_networking_repository.dart';
import '../datasources/speed_networking_remote_datasource.dart';
import '../models/speed_networking_match_model.dart';

class SpeedNetworkingRepositoryImpl implements SpeedNetworkingRepository {
  final SpeedNetworkingRemoteDataSource remoteDataSource;

  SpeedNetworkingRepositoryImpl({SpeedNetworkingRemoteDataSource? remoteDataSource})
      : remoteDataSource = remoteDataSource ?? SpeedNetworkingRemoteDataSourceImpl();

  @override
  Future<SpeedNetworkingEventDetailsEntity?> getActiveEvent() async {
    final model = await remoteDataSource.getActiveEvent();
    return model?.toEntity();
  }

  @override
  Future<SpeedNetworkingMatchEntity?> joinEvent({required String eventId}) async {
    final model = await remoteDataSource.joinEvent(eventId: eventId);
    return model != null ? _mapModelToEntity(model) : null;
  }

  @override
  Future<SpeedNetworkingMatchEntity?> getNextMatch({required String eventId}) async {
    final model = await remoteDataSource.getNextMatch(eventId: eventId);
    return model != null ? _mapModelToEntity(model) : null;
  }

  @override
  Future<void> leaveEvent({required String eventId}) {
    return remoteDataSource.leaveEvent(eventId: eventId);
  }

  @override
  Future<SpeedNetworkingMatchEntity?> sendHeartbeat({required String eventId}) async {
    final model = await remoteDataSource.sendHeartbeat(eventId: eventId);
    return model != null ? _mapModelToEntity(model) : null;
  }

  SpeedNetworkingMatchEntity _mapModelToEntity(SpeedNetworkingMatchModel model) {
    return SpeedNetworkingMatchEntity(
      eventId: model.eventId,
      eventTitle: model.eventTitle,
      roundDurationSeconds: model.roundDurationSeconds,
      currentRound: model.currentRound,
      totalRounds: model.totalRounds,
      channelId: model.channelId,
      token: model.token,
      agoraAppId: model.agoraAppId,
      isBreakRound: model.isBreakRound,
      hasMetAllPeers: model.hasMetAllPeers,
      message: model.message,
      remainingSeconds: model.remainingSeconds,
      eventStatus: model.eventStatus,
      roundPhase: model.roundPhase,
      activeAttendeesCount: model.activeAttendeesCount,
      breakDurationSeconds: model.breakDurationSeconds,
      peer: model.peer != null
          ? SpeedNetworkingPeerEntity(
              id: model.peer!.id,
              name: model.peer!.name,
              designation: model.peer!.designation,
              company: model.peer!.company,
              avatarUrl: model.peer!.avatarUrl,
              city: model.peer!.city,
              bio: model.peer!.bio,
              industry: model.peer!.industry,
              skills: model.peer!.skills,
              connectionStatus: model.peer!.connectionStatus,
            )
          : null,
    );
  }
}
