import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/speed_networking_repository.dart';
import '../../data/repositories_impl/speed_networking_repository_impl.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/usecases/get_next_speed_networking_match_usecase.dart';
import '../../domain/usecases/join_speed_networking_usecase.dart';
import '../../domain/usecases/leave_speed_networking_usecase.dart';
import 'speed_networking_event.dart';
import 'speed_networking_state.dart';

class SpeedNetworkingBloc extends Bloc<SpeedNetworkingEvent, SpeedNetworkingState> {
  final JoinSpeedNetworkingUseCase joinUseCase;
  final GetNextSpeedNetworkingMatchUseCase getNextMatchUseCase;
  final LeaveSpeedNetworkingUseCase leaveUseCase;

  SpeedNetworkingBloc({
    required this.joinUseCase,
    required this.getNextMatchUseCase,
    required this.leaveUseCase,
    SpeedNetworkingMatchEntity? initialMatch,
  }) : super(initialMatch != null
            ? SpeedNetworkingSuccess(match: initialMatch)
            : const SpeedNetworkingInitial()) {
    on<JoinSpeedNetworkingEvent>(_onJoin);
    on<PollSpeedNetworkingMatchEvent>(_onPollMatch);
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
    try {
      final match = await joinUseCase(eventId: event.eventId);
      if (match != null) {
        final current = state;
        if (current is! SpeedNetworkingSuccess ||
            current.match.channelId != match.channelId ||
            current.match.peer?.id != match.peer?.id ||
            current.match.isBreakRound != match.isBreakRound) {
          emit(SpeedNetworkingSuccess(match: match));
        }
      }
    } catch (_) {}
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
