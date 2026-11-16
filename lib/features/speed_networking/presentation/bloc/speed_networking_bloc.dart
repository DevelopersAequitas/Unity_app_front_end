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
import '../../../peers/domain/usecases/block_peer_usecase.dart';
import '../../../../core/services/agora_rtc_service.dart';
import 'speed_networking_call_coordinator.dart';
import 'speed_networking_event.dart';
import 'speed_networking_state.dart';
import 'speed_networking_timer_manager.dart';

class SpeedNetworkingBloc
    extends Bloc<SpeedNetworkingEvent, SpeedNetworkingState> {
  final JoinSpeedNetworkingUseCase joinUseCase;
  final SendSpeedNetworkingHeartbeatUseCase heartbeatUseCase;
  final GetNextSpeedNetworkingMatchUseCase nextMatchUseCase;
  final LeaveSpeedNetworkingUseCase leaveUseCase;
  final VerifySpeedNetworkingPaymentUseCase verifyPaymentUseCase;
  final GetSpeedNetworkingSummaryUseCase getSummaryUseCase;
  final BlockPeerUseCase? blockPeerUseCase;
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
    this.blockPeerUseCase,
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
    on<ToggleMicrophone>((_, emit) async {
      if (state is SpeedNetworkingInCall) {
        emit(await coordinator.toggleMicState(state as SpeedNetworkingInCall));
      }
    });
    on<ToggleVideoCamera>((_, emit) async {
      if (state is SpeedNetworkingInCall) {
        emit(
          await coordinator.toggleVideoState(state as SpeedNetworkingInCall),
        );
      }
    });
    on<SwitchCameraDevice>((_, emit) async {
      if (state is SpeedNetworkingInCall) {
        emit(await coordinator.switchCamState(state as SpeedNetworkingInCall));
      }
    });
    on<RemoteUserJoined>((e, emit) {
      if (state is SpeedNetworkingInCall) {
        emit(
          (state as SpeedNetworkingInCall).copyWith(
            remoteUid: e.uid,
            isRemoteVideoMuted: false,
          ),
        );
      }
    });
    on<RemoteUserLeft>((_, emit) {
      if (state is SpeedNetworkingInCall) {
        emit(
          (state as SpeedNetworkingInCall).copyWith(
            clearRemoteUid: true,
            isRemoteVideoMuted: false,
          ),
        );
        add(const RoundEnded());
      }
    });
    on<RemoteVideoMutedChanged>((e, emit) {
      if (state is SpeedNetworkingInCall) {
        emit(
          (state as SpeedNetworkingInCall).copyWith(
            isRemoteVideoMuted: e.isMuted,
          ),
        );
      }
    });
  }

  List<PeerProfileEntity> _buildInteractedPeers(SpeedNetworkingMatchEntity? m) {
    final map = <String, PeerProfileEntity>{};
    for (final p in _accumulatedPeers.values) {
      if (p.id.isNotEmpty) map[p.id] = p;
    }
    if (m != null) {
      if (m.peer != null && m.peer!.id.isNotEmpty) {
        map[m.peer!.id] = m.peer!;
      }
      for (final p in m.interactedPeers) {
        if (p.id.isNotEmpty) map[p.id] = p;
      }
    }
    return map.values.toList();
  }

  Future<void> _emitCompletedWithSummary(
    Emitter<SpeedNetworkingState> emit, {
    required String fallbackMessage,
    required int initialRounds,
    required List<PeerProfileEntity> localPeers,
  }) async {
    emit(
      SpeedNetworkingCompleted(
        eventId: _eventId,
        message: fallbackMessage,
        roundsCompleted: initialRounds > 0 ? initialRounds : localPeers.length,
        interactedPeers: localPeers,
      ),
    );
    try {
      final summary = await getSummaryUseCase(_eventId);
      final mergedPeersMap = <String, PeerProfileEntity>{};
      for (final p in localPeers) {
        if (p.id.isNotEmpty) mergedPeersMap[p.id] = p;
      }
      for (final p in summary.interactedPeers) {
        if (p.id.isNotEmpty) mergedPeersMap[p.id] = p;
      }
      final mergedPeers = mergedPeersMap.values.toList();
      final rounds = summary.roundsCompleted > 0
          ? summary.roundsCompleted
          : (initialRounds > 0 ? initialRounds : mergedPeers.length);

      emit(
        SpeedNetworkingCompleted(
          eventId: _eventId,
          message: summary.message.isNotEmpty
              ? summary.message
              : fallbackMessage,
          roundsCompleted: rounds,
          interactedPeers: mergedPeers,
        ),
      );
    } catch (_) {}
  }

  Future<void> _onJoin(
    JoinSpeedNetworkingSession e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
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

  Future<void> _onVerifyPayment(
    VerifyPaymentAndJoin e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    emit(const SpeedNetworkingLoading(message: 'Verifying payment...'));
    try {
      final ok = await verifyPaymentUseCase(
        eventId: e.eventId,
        razorpayOrderId: e.orderId,
        razorpayPaymentId: e.paymentId,
        razorpaySignature: e.signature,
      );
      if (ok) {
        add(JoinSpeedNetworkingSession(e.eventId));
      } else {
        emit(
          SpeedNetworkingError(
            message: 'Payment verification failed',
            eventId: e.eventId,
          ),
        );
      }
    } catch (err) {
      emit(SpeedNetworkingError(message: err.toString(), eventId: e.eventId));
    }
  }

  Future<void> _handleMatch(
    SpeedNetworkingMatchEntity m,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _timers.stopAll();
    if (m.requiresPayment && m.razorpayPayload != null) {
      emit(
        SpeedNetworkingPaymentRequired(
          eventId: _eventId,
          razorpayPayload: m.razorpayPayload!,
          message: m.message ?? 'Payment required to join.',
        ),
      );
      return;
    }
    if (m.circleRestricted || !m.canJoin) {
      emit(
        SpeedNetworkingAccessRestricted(
          eventId: _eventId,
          message: m.message ?? 'Session access restricted',
          isCircleRestricted: m.circleRestricted,
        ),
      );
      return;
    }
    if (m.completed || m.hasMetAllPeers) {
      await coordinator.leave();
      final localPeers = _buildInteractedPeers(m);
      final initialRounds = m.currentRound > 0
          ? m.currentRound
          : localPeers.length;
      await _emitCompletedWithSummary(
        emit,
        fallbackMessage: m.message ?? 'You have met all peers in this session.',
        initialRounds: initialRounds,
        localPeers: localPeers,
      );
      return;
    }
    if (!m.isWaiting && !m.isBreakRound && m.channelId.isNotEmpty) {
      if (m.peer != null && m.peer!.id.isNotEmpty) {
        _accumulatedPeers[m.peer!.id] = m.peer!;
      }
      final s = m.remainingSeconds > 0
          ? m.remainingSeconds
          : (m.roundDurationSeconds > 0 ? m.roundDurationSeconds : 180);
      emit(
        SpeedNetworkingInCall(eventId: _eventId, match: m, secondsRemaining: s),
      );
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
    emit(
      SpeedNetworkingWaitingRoom(
        eventId: _eventId,
        title: m.title,
        activeAttendeesCount: 0,
        message: m.message?.isNotEmpty == true
            ? m.message!
            : (m.isBreakRound
                  ? 'Break between rounds...'
                  : 'Waiting for next available peer...'),
      ),
    );
    _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
  }

  Future<void> _onHeartbeat(
    HeartbeatTriggered e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is SpeedNetworkingWaitingRoom) {
      try {
        final hb = await heartbeatUseCase(_eventId, userStatus: 'waiting');
        if (hb.match != null &&
            (hb.match!.completed || hb.match!.hasMetAllPeers)) {
          await _handleMatch(hb.match!, emit);
          return;
        }
        if (hb.hasActiveMatch &&
            hb.match != null &&
            !hb.match!.isWaiting &&
            !hb.match!.isBreakRound &&
            hb.match!.channelId.isNotEmpty) {
          await _handleMatch(hb.match!, emit);
        } else {
          final cur = state as SpeedNetworkingWaitingRoom;
          emit(
            SpeedNetworkingWaitingRoom(
              eventId: cur.eventId,
              title: cur.title,
              activeAttendeesCount: hb.activeAttendeesCount,
              message: hb.match?.message ?? cur.message,
            ),
          );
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
        if (hb.match != null &&
            (hb.match!.completed || hb.match!.hasMetAllPeers)) {
          await _handleMatch(hb.match!, emit);
          return;
        }
        if (hb.hasActiveMatch &&
            hb.match != null &&
            !hb.match!.isWaiting &&
            !hb.match!.isBreakRound) {
          emit(
            cur.copyWith(
              incomingMatch: hb.match,
              incomingPeer: hb.match!.peer ?? hb.incomingMatchPeer,
            ),
          );
        } else if (hb.incomingMatchPeer != null) {
          emit(cur.copyWith(incomingPeer: hb.incomingMatchPeer));
        }
      } catch (_) {}
    }
  }

  Future<void> _onRoundEnded(
    RoundEnded e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingInCall) return;
    final cur = state as SpeedNetworkingInCall;
    _timers.stopAll();
    await coordinator.leave();

    if (cur.match.peer != null && cur.match.peer!.id.isNotEmpty) {
      _accumulatedPeers[cur.match.peer!.id] = cur.match.peer!;
    }
    final allPeers = _buildInteractedPeers(cur.match);
    final completedRoundNumber = cur.match.currentRound > 0
        ? cur.match.currentRound
        : allPeers.length;

    // Always show the Round Complete screen first after finishing a round
    emit(
      SpeedNetworkingRoundFinished(
        eventId: _eventId,
        lastMetPeer: cur.match.peer,
        currentRound: completedRoundNumber,
        totalRounds: cur.match.totalRounds,
        interactedPeers: allPeers,
      ),
    );
  }

  Future<void> _onStartBreak(
    StartBreak e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _timers.stopAll();
    await coordinator.leave();
    final seconds = e.durationMinutes * 60;
    emit(
      SpeedNetworkingOnBreak(
        eventId: _eventId,
        secondsRemaining: seconds,
        totalDurationSeconds: seconds,
      ),
    );
    _timers.startBreakCountdown(() => add(const BreakTimerTicked()));
    _timers.startHeartbeat(
      () => add(const HeartbeatTriggered()),
      intervalSeconds: 3,
    );
  }

  void _onBreakTimerTick(
    BreakTimerTicked e,
    Emitter<SpeedNetworkingState> emit,
  ) {
    if (state is! SpeedNetworkingOnBreak) return;
    final cur = state as SpeedNetworkingOnBreak;
    if (cur.secondsRemaining > 1) {
      emit(cur.copyWith(secondsRemaining: cur.secondsRemaining - 1));
    } else {
      _timers.stopBreakCountdown();
      final peers = _buildInteractedPeers(null);
      emit(
        SpeedNetworkingRoundFinished(
          eventId: _eventId,
          lastMetPeer: peers.isNotEmpty ? peers.last : null,
          currentRound: peers.length,
          totalRounds: 0,
          interactedPeers: peers,
        ),
      );
    }
  }

  void _onEndBreakEarly(EndBreakEarly e, Emitter<SpeedNetworkingState> emit) {
    _timers.stopBreakCountdown();
    add(const NextMatchRequested());
  }

  Future<void> _onAcceptIncomingMatch(
    AcceptIncomingMatch e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingOnBreak) return;
    final cur = state as SpeedNetworkingOnBreak;
    _timers.stopBreakCountdown();
    if (cur.incomingMatch != null && cur.incomingMatch!.channelId.isNotEmpty) {
      await _handleMatch(cur.incomingMatch!, emit);
    } else {
      add(const NextMatchRequested());
    }
  }

  void _onDeclineIncomingMatch(
    DeclineIncomingMatch e,
    Emitter<SpeedNetworkingState> emit,
  ) {
    if (state is! SpeedNetworkingOnBreak) return;
    final cur = state as SpeedNetworkingOnBreak;
    emit(cur.copyWith(clearIncoming: true));
  }

  Future<void> _onInCallSync(
    InCallSyncTriggered e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingInCall) return;
    try {
      final hb = await heartbeatUseCase(_eventId, userStatus: 'in_call');
      if (state is! SpeedNetworkingInCall) return;
      final cur = state as SpeedNetworkingInCall;

      if (hb.match != null) {
        final m = hb.match!;
        // If backend switched directly to a brand new active match channel
        if (!m.isWaiting &&
            !m.isBreakRound &&
            !m.completed &&
            !m.hasMetAllPeers &&
            m.channelId.isNotEmpty &&
            m.channelId != cur.match.channelId) {
          await _handleMatch(m, emit);
          return;
        }

        // If backend says the current round/match ended (break, waiting, completed, or 0s left),
        // show the Round Complete screen instead of skipping to Waiting Room!
        if (m.completed ||
            m.hasMetAllPeers ||
            m.isBreakRound ||
            m.isWaiting ||
            (m.remainingSeconds <= 0 && cur.secondsRemaining <= 3)) {
          await _onRoundEnded(const RoundEnded(), emit);
          return;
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

  Future<void> _onNextMatch(
    NextMatchRequested e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _timers.stopAll();
    await coordinator.leave();
    emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
    try {
      final nextMatch = await nextMatchUseCase(_eventId);
      await _handleMatch(nextMatch, emit);
    } catch (err) {
      final localPeers = _buildInteractedPeers(null);
      if (localPeers.isNotEmpty) {
        await _emitCompletedWithSummary(
          emit,
          fallbackMessage:
          'You have completed all speed collaboration rounds! Great job expanding your network.',
          initialRounds: localPeers.length,
          localPeers: localPeers,
        );
      } else {
        emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
      }
    }
  }

  Future<void> _onLeave(
    LeaveSpeedNetworkingSession e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _timers.stopAll();
    await coordinator.leave();
    try {
      await leaveUseCase(_eventId);
    } catch (_) {}
    final localPeers = _buildInteractedPeers(null);
    await _emitCompletedWithSummary(
      emit,
      fallbackMessage:
      'All speed collaboration rounds have concluded. Great conversations and connections made!',
      initialRounds: localPeers.length,
      localPeers: localPeers,
    );
  }

  @override
  Future<void> close() {
    _timers.stopAll();
    coordinator.dispose();
    return super.close();
  }
}
