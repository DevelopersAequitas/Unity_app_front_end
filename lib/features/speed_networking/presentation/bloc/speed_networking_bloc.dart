import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/usecases/get_next_speed_networking_match_usecase.dart';
import '../../domain/usecases/join_speed_networking_usecase.dart';
import '../../domain/usecases/leave_speed_networking_usecase.dart';
import '../../domain/usecases/send_speed_networking_heartbeat_usecase.dart';
import '../../../../core/services/agora_rtc_service.dart';
import 'speed_networking_call_coordinator.dart';
import 'speed_networking_event.dart';
import 'speed_networking_state.dart';
import 'speed_networking_timer_manager.dart';

class SpeedNetworkingBloc extends Bloc<SpeedNetworkingEvent, SpeedNetworkingState> {
  final JoinSpeedNetworkingUseCase joinUseCase;
  final SendSpeedNetworkingHeartbeatUseCase heartbeatUseCase;
  final GetNextSpeedNetworkingMatchUseCase nextMatchUseCase;
  final LeaveSpeedNetworkingUseCase leaveUseCase;
  final SpeedNetworkingCallCoordinator coordinator;
  final SpeedNetworkingTimerManager _timers = SpeedNetworkingTimerManager();
  String _eventId = '';

  SpeedNetworkingBloc({
    required this.joinUseCase,
    required this.heartbeatUseCase,
    required this.nextMatchUseCase,
    required this.leaveUseCase,
    required this.coordinator,
  }) : super(const SpeedNetworkingInitial()) {
    on<JoinSpeedNetworkingSession>(_onJoin);
    on<HeartbeatTriggered>(_onHeartbeat);
    on<InCallSyncTriggered>(_onInCallSync);
    on<CallTimerTicked>(_onTimerTick);
    on<NextMatchRequested>(_onNextMatch);
    on<LeaveSpeedNetworkingSession>(_onLeave);
    on<ToggleMicrophone>((_, emit) async {
      if (state is SpeedNetworkingInCall) emit(await coordinator.toggleMicState(state as SpeedNetworkingInCall));
    });
    on<ToggleVideoCamera>((_, emit) async {
      if (state is SpeedNetworkingInCall) emit(await coordinator.toggleVideoState(state as SpeedNetworkingInCall));
    });
    on<SwitchCameraDevice>((_, emit) async {
      if (state is SpeedNetworkingInCall) emit(await coordinator.switchCamState(state as SpeedNetworkingInCall));
    });
    on<RemoteUserJoined>((e, emit) => _setRemote(e.uid, emit));
    on<RemoteUserLeft>((_, emit) => _onPeerLeft(emit));
  }

  Future<void> _onJoin(JoinSpeedNetworkingSession e, Emitter<SpeedNetworkingState> emit) async {
    _eventId = e.eventId;
    emit(const SpeedNetworkingLoading(message: 'Joining session...'));
    try {
      await AgoraRtcService.requestPermissions();
      await coordinator.init(
        onUserJoined: (uid) => add(RemoteUserJoined(uid)),
        onUserLeft: () => add(const RemoteUserLeft(0)),
      );
      final match = await joinUseCase(e.eventId);
      await _handleMatch(match, emit);
    } catch (err) {
      emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
    }
  }

  Future<void> _handleMatch(SpeedNetworkingMatchEntity m, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    if (m.completed || m.hasMetAllPeers) {
      await coordinator.leave();
      emit(SpeedNetworkingCompleted(eventId: _eventId, message: m.message ?? 'Met all peers', roundsCompleted: m.currentRound));
      return;
    }
    if (m.peer != null && m.channelId.isNotEmpty) {
      final s = m.remainingSeconds > 0 ? m.remainingSeconds : 180;
      emit(SpeedNetworkingInCall(eventId: _eventId, match: m, secondsRemaining: s));
      _timers.startCallCountdown(() => add(const CallTimerTicked()));
      _timers.startCallSync(() => add(const InCallSyncTriggered()));
      await coordinator.join(m.channelId, m.agoraToken);
      return;
    }
    await coordinator.leave();
    emit(SpeedNetworkingWaitingRoom(eventId: _eventId, title: m.title, activeAttendeesCount: 0, message: m.message ?? 'Waiting for peer...'));
    _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
  }

  Future<void> _onHeartbeat(HeartbeatTriggered e, Emitter<SpeedNetworkingState> emit) async {
    if (state is! SpeedNetworkingWaitingRoom) return;
    try {
      final hb = await heartbeatUseCase(_eventId);
      if (hb.hasActiveMatch && hb.match != null) {
        await _handleMatch(hb.match!, emit);
      } else {
        final cur = state as SpeedNetworkingWaitingRoom;
        emit(SpeedNetworkingWaitingRoom(eventId: cur.eventId, title: cur.title, activeAttendeesCount: hb.activeAttendeesCount, message: cur.message));
      }
    } catch (_) {}
  }

  Future<void> _onInCallSync(InCallSyncTriggered e, Emitter<SpeedNetworkingState> emit) async {
    if (state is! SpeedNetworkingInCall) return;
    try {
      final hb = await heartbeatUseCase(_eventId);
      if (hb.match != null) {
        final cur = state as SpeedNetworkingInCall;
        if (hb.match!.completed || hb.match!.hasMetAllPeers || hb.match!.isWaiting ||
            (hb.match!.channelId.isNotEmpty && hb.match!.channelId != cur.match.channelId)) {
          await _handleMatch(hb.match!, emit);
        }
      }
    } catch (_) {}
  }

  void _onTimerTick(CallTimerTicked e, Emitter<SpeedNetworkingState> emit) {
    if (state is! SpeedNetworkingInCall) return;
    final cur = state as SpeedNetworkingInCall;
    if (cur.secondsRemaining > 1) {
      emit(cur.copyWith(secondsRemaining: cur.secondsRemaining - 1));
    } else {
      add(const NextMatchRequested());
    }
  }

  Future<void> _onNextMatch(NextMatchRequested e, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    await coordinator.leave();
    emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
    try {
      final match = await nextMatchUseCase(_eventId);
      await _handleMatch(match, emit);
    } catch (err) {
      emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
    }
  }

  Future<void> _onLeave(LeaveSpeedNetworkingSession e, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    await coordinator.leave();
    try { await leaveUseCase(_eventId); } catch (_) {}
    emit(SpeedNetworkingCompleted(eventId: _eventId, message: 'You have left the session.', roundsCompleted: 0));
  }

  void _onPeerLeft(Emitter<SpeedNetworkingState> emit) {
    if (state is SpeedNetworkingInCall) {
      _setRemote(null, emit);
      add(const NextMatchRequested());
    }
  }

  void _setRemote(int? uid, Emitter<SpeedNetworkingState> emit) {
    if (state is SpeedNetworkingInCall) {
      emit((state as SpeedNetworkingInCall).copyWith(remoteUid: uid, clearRemoteUid: uid == null));
    }
  }

  @override
  Future<void> close() {
    _timers.stopAll();
    coordinator.dispose();
    return super.close();
  }
}
