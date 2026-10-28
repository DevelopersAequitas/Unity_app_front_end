import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/usecases/get_next_speed_networking_match_usecase.dart';
import '../../domain/usecases/get_speed_networking_summary_usecase.dart';
import '../../domain/usecases/join_speed_networking_usecase.dart';
import '../../domain/usecases/leave_speed_networking_usecase.dart';
import '../../domain/usecases/send_speed_networking_heartbeat_usecase.dart';
import '../../domain/usecases/verify_speed_networking_payment_usecase.dart';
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
  final VerifySpeedNetworkingPaymentUseCase verifyPaymentUseCase;
  final GetSpeedNetworkingSummaryUseCase getSummaryUseCase;
  final SpeedNetworkingCallCoordinator coordinator;
  final SpeedNetworkingTimerManager _timers = SpeedNetworkingTimerManager();
  final Map<String, PeerProfileEntity> _accumulatedPeers = {};
  String _eventId = '';

  SpeedNetworkingBloc({
    required this.joinUseCase,
    required this.heartbeatUseCase,
    required this.nextMatchUseCase,
    required this.leaveUseCase,
    required this.verifyPaymentUseCase,
    required this.getSummaryUseCase,
    required this.coordinator,
  }) : super(const SpeedNetworkingInitial()) {
    on<JoinSpeedNetworkingSession>(_onJoin);
    on<VerifyPaymentAndJoin>(_onVerifyPayment);
    on<HeartbeatTriggered>(_onHeartbeat);
    on<InCallSyncTriggered>(_onInCallSync);
    on<CallTimerTicked>(_onTimerTick);
    on<RoundEnded>(_onRoundEnded);
    on<StartBreak>(_onStartBreak);
    on<BreakTimerTicked>(_onBreakTimerTick);
    on<EndBreakEarly>(_onEndBreakEarly);
    on<AcceptIncomingMatch>(_onAcceptIncomingMatch);
    on<DeclineIncomingMatch>(_onDeclineIncomingMatch);
    on<NextMatchRequested>(_onNextMatch);
    on<LeaveSpeedNetworkingSession>(_onLeave);
    on<ToggleMicrophone>((_, emit) async { if (state is SpeedNetworkingInCall) emit(await coordinator.toggleMicState(state as SpeedNetworkingInCall)); });
    on<ToggleVideoCamera>((_, emit) async { if (state is SpeedNetworkingInCall) emit(await coordinator.toggleVideoState(state as SpeedNetworkingInCall)); });
    on<SwitchCameraDevice>((_, emit) async { if (state is SpeedNetworkingInCall) emit(await coordinator.switchCamState(state as SpeedNetworkingInCall)); });
    on<RemoteUserJoined>((e, emit) {
      if (state is SpeedNetworkingInCall) {
        emit((state as SpeedNetworkingInCall).copyWith(
          remoteUid: e.uid,
          isRemoteVideoMuted: false,
        ));
      }
    });
    on<RemoteUserLeft>((_, emit) {
      if (state is SpeedNetworkingInCall) {
        emit((state as SpeedNetworkingInCall).copyWith(
          clearRemoteUid: true,
          isRemoteVideoMuted: false,
        ));
        add(const RoundEnded());
      }
    });
    on<RemoteVideoMutedChanged>((e, emit) {
      if (state is SpeedNetworkingInCall) {
        emit((state as SpeedNetworkingInCall).copyWith(
          isRemoteVideoMuted: e.isMuted,
        ));
      }
    });
  }

  List<PeerProfileEntity> _buildInteractedPeers(SpeedNetworkingMatchEntity? m) {
    final map = <String, PeerProfileEntity>{};
    for (final p in _accumulatedPeers.values) {
      if (p.id.isNotEmpty) map[p.id] = p;
    }
    if (m != null) {
      for (final p in m.interactedPeers) {
        if (p.id.isNotEmpty) map[p.id] = p;
      }
    }
    return map.values.toList();
  }

  Future<void> _onJoin(JoinSpeedNetworkingSession e, Emitter<SpeedNetworkingState> emit) async {
    _eventId = e.eventId;
    _accumulatedPeers.clear();
    emit(const SpeedNetworkingLoading(message: 'Joining session...'));
    try {
      await AgoraRtcService.requestPermissions();
      await coordinator.init(
        onUserJoined: (uid) => add(RemoteUserJoined(uid)),
        onUserLeft: () => add(const RemoteUserLeft(0)),
        onRemoteVideoMuted: (uid, isMuted) =>
            add(RemoteVideoMutedChanged(uid: uid, isMuted: isMuted)),
      );
      await _handleMatch(await joinUseCase(e.eventId), emit);
    } catch (err) {
      emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
    }
  }

  Future<void> _onVerifyPayment(VerifyPaymentAndJoin e, Emitter<SpeedNetworkingState> emit) async {
    emit(const SpeedNetworkingLoading(message: 'Verifying payment...'));
    try {
      final ok = await verifyPaymentUseCase(eventId: e.eventId, razorpayOrderId: e.orderId, razorpayPaymentId: e.paymentId, razorpaySignature: e.signature);
      if (ok) {
        add(JoinSpeedNetworkingSession(e.eventId));
      } else {
        emit(SpeedNetworkingError(message: 'Payment verification failed', eventId: e.eventId));
      }
    } catch (err) {
      emit(SpeedNetworkingError(message: err.toString(), eventId: e.eventId));
    }
  }

  Future<void> _handleMatch(SpeedNetworkingMatchEntity m, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    if (m.requiresPayment && m.razorpayPayload != null) {
      emit(SpeedNetworkingPaymentRequired(eventId: _eventId, razorpayPayload: m.razorpayPayload!, message: m.message ?? 'Payment required to join.'));
      return;
    }
    if (m.circleRestricted || !m.canJoin) {
      emit(SpeedNetworkingAccessRestricted(eventId: _eventId, message: m.message ?? 'Session access restricted', isCircleRestricted: m.circleRestricted));
      return;
    }
    if (m.completed || m.hasMetAllPeers) {
      await coordinator.leave();
      final localPeers = _buildInteractedPeers(m);
      final initialRounds = m.currentRound > 0 ? m.currentRound : localPeers.length;
      emit(SpeedNetworkingCompleted(
        eventId: _eventId,
        message: m.message ?? 'You have met all peers in this session.',
        roundsCompleted: initialRounds,
        interactedPeers: localPeers,
      ));
      try {
        final summary = await getSummaryUseCase(_eventId);
        if (summary.interactedPeers.isNotEmpty || summary.completed) {
          emit(SpeedNetworkingCompleted(
            eventId: _eventId,
            message: summary.message.isNotEmpty
                ? summary.message
                : (m.message ?? 'You have met all peers in this session.'),
            roundsCompleted: summary.roundsCompleted > 0
                ? summary.roundsCompleted
                : initialRounds,
            interactedPeers: summary.interactedPeers.isNotEmpty
                ? summary.interactedPeers
                : localPeers,
          ));
        }
      } catch (_) {}
      return;
    }
    if (!m.isWaiting && !m.isBreakRound && m.channelId.isNotEmpty) {
      if (m.peer != null && m.peer!.id.isNotEmpty) {
        _accumulatedPeers[m.peer!.id] = m.peer!;
      }
      final s = m.remainingSeconds > 0 ? m.remainingSeconds : 180;
      emit(SpeedNetworkingInCall(eventId: _eventId, match: m, secondsRemaining: s));
      _timers.startCallCountdown(() => add(const CallTimerTicked()));
      _timers.startCallSync(() => add(const InCallSyncTriggered()));
      if (m.agoraAppId != null && m.agoraAppId!.isNotEmpty) {
        await coordinator.init(
          appId: m.agoraAppId,
          onUserJoined: (uid) => add(RemoteUserJoined(uid)),
          onUserLeft: () => add(const RemoteUserLeft(0)),
          onRemoteVideoMuted: (uid, isMuted) =>
              add(RemoteVideoMutedChanged(uid: uid, isMuted: isMuted)),
        );
      }
      await coordinator.join(m.channelId, m.agoraToken);
      return;
    }
    await coordinator.leave();
    emit(SpeedNetworkingWaitingRoom(
      eventId: _eventId,
      title: m.title,
      activeAttendeesCount: 0,
      message: m.message?.isNotEmpty == true ? m.message! : (m.isBreakRound ? 'Break between rounds...' : 'Waiting for next available peer...'),
    ));
    _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
  }

  Future<void> _onHeartbeat(HeartbeatTriggered e, Emitter<SpeedNetworkingState> emit) async {
    if (state is SpeedNetworkingWaitingRoom) {
      try {
        final hb = await heartbeatUseCase(_eventId, userStatus: 'waiting');
        if (hb.hasActiveMatch && hb.match != null && !hb.match!.isWaiting && !hb.match!.isBreakRound) {
          await _handleMatch(hb.match!, emit);
        } else {
          final cur = state as SpeedNetworkingWaitingRoom;
          emit(SpeedNetworkingWaitingRoom(
            eventId: cur.eventId,
            title: cur.title,
            activeAttendeesCount: hb.activeAttendeesCount,
            message: hb.match?.message ?? cur.message,
          ));
        }
      } catch (_) {}
    } else if (state is SpeedNetworkingOnBreak) {
      try {
        final cur = state as SpeedNetworkingOnBreak;
        final hb = await heartbeatUseCase(
          _eventId,
          userStatus: 'on_break',
          breakRemainingSeconds: cur.secondsRemaining,
        );
        if (hb.hasActiveMatch && hb.match != null && !hb.match!.isWaiting && !hb.match!.isBreakRound) {
          emit(cur.copyWith(
            incomingMatch: hb.match,
            incomingPeer: hb.match!.peer ?? hb.incomingMatchPeer,
          ));
        } else if (hb.incomingMatchPeer != null) {
          emit(cur.copyWith(
            incomingPeer: hb.incomingMatchPeer,
          ));
        }
      } catch (_) {}
    }
  }

  Future<void> _onRoundEnded(RoundEnded e, Emitter<SpeedNetworkingState> emit) async {
    if (state is! SpeedNetworkingInCall) return;
    final cur = state as SpeedNetworkingInCall;
    _timers.stopAll();
    await coordinator.leave();

    if (cur.match.peer != null && cur.match.peer!.id.isNotEmpty) {
      _accumulatedPeers[cur.match.peer!.id] = cur.match.peer!;
    }
    final allPeers = _buildInteractedPeers(cur.match);

    if (cur.match.hasMetAllPeers ||
        (cur.match.totalRounds > 0 && cur.match.currentRound >= cur.match.totalRounds)) {
      emit(SpeedNetworkingCompleted(
        eventId: _eventId,
        message: 'You have completed all speed networking rounds! Great job expanding your network.',
        roundsCompleted: cur.match.currentRound,
        interactedPeers: allPeers,
      ));
      return;
    }

    emit(SpeedNetworkingRoundFinished(
      eventId: _eventId,
      lastMetPeer: cur.match.peer,
      currentRound: cur.match.currentRound,
      totalRounds: cur.match.totalRounds,
      interactedPeers: allPeers,
    ));
  }

  Future<void> _onStartBreak(StartBreak e, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    await coordinator.leave();
    final seconds = e.durationMinutes * 60;
    emit(SpeedNetworkingOnBreak(
      eventId: _eventId,
      secondsRemaining: seconds,
      totalDurationSeconds: seconds,
    ));
    _timers.startBreakCountdown(() => add(const BreakTimerTicked()));
    _timers.startHeartbeat(() => add(const HeartbeatTriggered()), intervalSeconds: 3);
  }

  void _onBreakTimerTick(BreakTimerTicked e, Emitter<SpeedNetworkingState> emit) {
    if (state is! SpeedNetworkingOnBreak) return;
    final cur = state as SpeedNetworkingOnBreak;
    if (cur.secondsRemaining > 1) {
      emit(cur.copyWith(secondsRemaining: cur.secondsRemaining - 1));
    } else {
      _timers.stopBreakCountdown();
      emit(SpeedNetworkingRoundFinished(
        eventId: _eventId,
        lastMetPeer: null,
        currentRound: 0,
        totalRounds: 0,
        interactedPeers: _buildInteractedPeers(null),
      ));
    }
  }

  void _onEndBreakEarly(EndBreakEarly e, Emitter<SpeedNetworkingState> emit) {
    _timers.stopBreakCountdown();
    add(const NextMatchRequested());
  }

  Future<void> _onAcceptIncomingMatch(AcceptIncomingMatch e, Emitter<SpeedNetworkingState> emit) async {
    if (state is! SpeedNetworkingOnBreak) return;
    final cur = state as SpeedNetworkingOnBreak;
    _timers.stopBreakCountdown();
    if (cur.incomingMatch != null && cur.incomingMatch!.channelId.isNotEmpty) {
      await _handleMatch(cur.incomingMatch!, emit);
    } else {
      add(const NextMatchRequested());
    }
  }

  void _onDeclineIncomingMatch(DeclineIncomingMatch e, Emitter<SpeedNetworkingState> emit) {
    if (state is! SpeedNetworkingOnBreak) return;
    final cur = state as SpeedNetworkingOnBreak;
    emit(cur.copyWith(clearIncoming: true));
  }

  Future<void> _onInCallSync(InCallSyncTriggered e, Emitter<SpeedNetworkingState> emit) async {
    if (state is! SpeedNetworkingInCall) return;
    try {
      final hb = await heartbeatUseCase(_eventId);
      if (hb.match != null) {
        final cur = state as SpeedNetworkingInCall;
        if (hb.match!.completed || hb.match!.hasMetAllPeers || hb.match!.isWaiting || hb.match!.isBreakRound || (hb.match!.channelId.isNotEmpty && hb.match!.channelId != cur.match.channelId)) {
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
      add(const RoundEnded());
    }
  }

  Future<void> _onNextMatch(NextMatchRequested e, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    await coordinator.leave();
    emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
    try {
      await _handleMatch(await nextMatchUseCase(_eventId), emit);
    } catch (err) {
      emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
    }
  }

  Future<void> _onLeave(LeaveSpeedNetworkingSession e, Emitter<SpeedNetworkingState> emit) async {
    _timers.stopAll();
    await coordinator.leave();
    try { await leaveUseCase(_eventId); } catch (_) {}
    final localPeers = _buildInteractedPeers(null);
    emit(SpeedNetworkingCompleted(
      eventId: _eventId,
      message: 'You have left the session.',
      roundsCompleted: localPeers.length,
      interactedPeers: localPeers,
    ));
    try {
      final summary = await getSummaryUseCase(_eventId);
      if (summary.interactedPeers.isNotEmpty || summary.completed) {
        emit(SpeedNetworkingCompleted(
          eventId: _eventId,
          message: summary.message.isNotEmpty ? summary.message : 'You have left the session.',
          roundsCompleted: summary.roundsCompleted > 0 ? summary.roundsCompleted : localPeers.length,
          interactedPeers: summary.interactedPeers.isNotEmpty ? summary.interactedPeers : localPeers,
        ));
      }
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _timers.stopAll();
    coordinator.dispose();
    return super.close();
  }
}
