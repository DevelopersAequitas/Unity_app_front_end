import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/speed_networking_repository.dart';
import '../../data/repositories_impl/speed_networking_repository_impl.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/usecases/get_next_speed_networking_match_usecase.dart';
import '../../domain/usecases/join_speed_networking_usecase.dart';
import '../../domain/usecases/leave_speed_networking_usecase.dart';
import '../../domain/usecases/send_speed_networking_heartbeat_usecase.dart';
import 'speed_networking_event.dart';
import 'speed_networking_state.dart';

class SpeedNetworkingBloc extends Bloc<SpeedNetworkingEvent, SpeedNetworkingState> {
  final JoinSpeedNetworkingUseCase joinUseCase;
  final GetNextSpeedNetworkingMatchUseCase getNextMatchUseCase;
  final LeaveSpeedNetworkingUseCase leaveUseCase;
  final SendSpeedNetworkingHeartbeatUseCase heartbeatUseCase;

  SpeedNetworkingBloc({
    required this.joinUseCase,
    required this.getNextMatchUseCase,
    required this.leaveUseCase,
    required this.heartbeatUseCase,
    SpeedNetworkingMatchEntity? initialMatch,
  }) : super(initialMatch != null
            ? SpeedNetworkingSuccess(match: initialMatch)
            : const SpeedNetworkingInitial()) {
    on<JoinSpeedNetworkingEvent>(_onJoin);
    on<PollSpeedNetworkingMatchEvent>(_onPollMatch);
    on<HeartbeatSpeedNetworkingEvent>(_onHeartbeat);
    on<TransitionToBreakSpeedNetworkingEvent>(_onTransitionToBreak);
    on<GetNextPeerSpeedNetworkingEvent>(_onGetNextPeer);
    on<LeaveSpeedNetworkingSessionEvent>(_onLeave);
  }

  factory SpeedNetworkingBloc.create({
    SpeedNetworkingRepository? repository,
    SpeedNetworkingMatchEntity? initialMatch,
  }) {
    final repo = repository ?? SpeedNetworkingRepositoryImpl();
    return SpeedNetworkingBloc(
      joinUseCase: JoinSpeedNetworkingUseCase(repo),
      getNextMatchUseCase: GetNextSpeedNetworkingMatchUseCase(repo),
      leaveUseCase: LeaveSpeedNetworkingUseCase(repo),
      heartbeatUseCase: SendSpeedNetworkingHeartbeatUseCase(repo),
      initialMatch: initialMatch,
    );
  }

  Future<void> _onJoin(
    JoinSpeedNetworkingEvent event,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    emit(const SpeedNetworkingLoading(message: 'Joining speed networking...'));
    try {
      final match = await joinUseCase(eventId: event.eventId);
      if (match != null) {
        emit(SpeedNetworkingSuccess(match: match));
      } else {
        emit(const SpeedNetworkingError(
          'Unable to join event: No active session or round available for this event.',
        ));
      }
    } catch (e) {
      emit(SpeedNetworkingError('Failed to join event: $e'));
    }
  }

  Future<void> _onPollMatch(
    PollSpeedNetworkingMatchEvent event,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    await _handleHeartbeatSync(event.eventId, emit);
  }

  Future<void> _onHeartbeat(
    HeartbeatSpeedNetworkingEvent event,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    await _handleHeartbeatSync(event.eventId, emit);
  }

  Future<void> _handleHeartbeatSync(
    String eventId,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    try {
      final syncMatch = await heartbeatUseCase(eventId: eventId);
      if (syncMatch != null) {
        final current = state;
        if (current is SpeedNetworkingSuccess) {
          final old = current.match;
          if (old.channelId != syncMatch.channelId ||
              old.roundPhase != syncMatch.roundPhase ||
              old.currentRound != syncMatch.currentRound ||
              old.eventStatus != syncMatch.eventStatus ||
              old.peer?.id != syncMatch.peer?.id ||
              old.isBreakRound != syncMatch.isBreakRound ||
              old.hasMetAllPeers != syncMatch.hasMetAllPeers ||
              old.activeAttendeesCount != syncMatch.activeAttendeesCount) {
            emit(SpeedNetworkingSuccess(match: syncMatch));
          }
        } else {
          emit(SpeedNetworkingSuccess(match: syncMatch));
        }
      }
    } catch (_) {}
  }

  void _onTransitionToBreak(
    TransitionToBreakSpeedNetworkingEvent event,
    Emitter<SpeedNetworkingState> emit,
  ) {
    final current = state;
    if (current is SpeedNetworkingSuccess) {
      final old = current.match;
      emit(SpeedNetworkingSuccess(
        match: SpeedNetworkingMatchEntity(
          eventId: old.eventId,
          eventTitle: old.eventTitle,
          roundDurationSeconds: old.roundDurationSeconds,
          currentRound: old.currentRound,
          totalRounds: old.totalRounds,
          channelId: '',
          token: '',
          agoraAppId: old.agoraAppId,
          isBreakRound: true,
          hasMetAllPeers: old.hasMetAllPeers,
          message: old.message,
          peer: old.peer,
          remainingSeconds: event.breakSeconds ?? old.breakDurationSeconds,
          eventStatus: old.eventStatus,
          roundPhase: 'break',
          activeAttendeesCount: old.activeAttendeesCount,
          breakDurationSeconds: old.breakDurationSeconds,
        ),
      ));
    }
  }

  Future<void> _onGetNextPeer(
    GetNextPeerSpeedNetworkingEvent event,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    final current = state;
    if (current is SpeedNetworkingSuccess) {
      emit(current.copyWith(isSwitchingPeer: true));
    } else {
      emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
    }

    try {
      final nextMatch = await getNextMatchUseCase(eventId: event.eventId);
      if (nextMatch != null) {
        emit(SpeedNetworkingSuccess(match: nextMatch));
      } else if (current is SpeedNetworkingSuccess) {
        emit(SpeedNetworkingSuccess(
          match: SpeedNetworkingMatchEntity(
            eventId: event.eventId,
            eventTitle: current.match.eventTitle,
            roundDurationSeconds: current.match.roundDurationSeconds,
            currentRound: current.match.currentRound,
            totalRounds: current.match.totalRounds,
            channelId: '',
            token: '',
            isBreakRound: true,
            hasMetAllPeers: true,
          ),
        ));
      } else {
        emit(const SpeedNetworkingError('No more peers available.'));
      }
    } catch (e) {
      emit(SpeedNetworkingError('Failed to switch peer: $e'));
    }
  }

  Future<void> _onLeave(
    LeaveSpeedNetworkingSessionEvent event,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    try {
      await leaveUseCase(eventId: event.eventId);
    } catch (_) {}
  }
}
