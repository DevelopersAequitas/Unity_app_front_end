import 'dart:async';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/entities/speed_networking_event_entity.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/usecases/block_speed_networking_peer_usecase.dart';
import '../../domain/usecases/get_next_speed_networking_match_usecase.dart';
import '../../domain/usecases/get_speed_networking_blocked_peers_usecase.dart';
import '../../domain/usecases/get_speed_networking_event_details_usecase.dart';
import '../../domain/usecases/get_speed_networking_summary_usecase.dart';
import '../../domain/usecases/join_speed_networking_usecase.dart';
import '../../domain/usecases/leave_speed_networking_usecase.dart';
import '../../domain/usecases/send_speed_networking_heartbeat_usecase.dart';
import '../../domain/usecases/submit_speed_networking_match_action_usecase.dart';
import '../../domain/usecases/unblock_speed_networking_peer_usecase.dart';
import '../../domain/usecases/verify_speed_networking_payment_usecase.dart';
import '../../../../core/services/agora_rtc_service.dart';
import 'speed_networking_call_coordinator.dart';
import 'speed_networking_event.dart';
import 'speed_networking_state.dart';
import 'speed_networking_timer_manager.dart';

class SpeedNetworkingBloc
    extends Bloc<SpeedNetworkingEvent, SpeedNetworkingState> {
  static const int defaultMatchPreviewSeconds = 15;

  final JoinSpeedNetworkingUseCase joinUseCase;
  final SendSpeedNetworkingHeartbeatUseCase heartbeatUseCase;
  final GetNextSpeedNetworkingMatchUseCase nextMatchUseCase;
  final LeaveSpeedNetworkingUseCase leaveUseCase;
  final VerifySpeedNetworkingPaymentUseCase verifyPaymentUseCase;
  final GetSpeedNetworkingSummaryUseCase getSummaryUseCase;
  final SubmitSpeedNetworkingMatchActionUseCase submitMatchActionUseCase;
  final GetSpeedNetworkingBlockedPeersUseCase getBlockedPeersUseCase;
  final BlockSpeedNetworkingPeerUseCase blockSpeedNetworkingPeerUseCase;
  final UnblockSpeedNetworkingPeerUseCase unblockSpeedNetworkingPeerUseCase;
  final GetSpeedNetworkingEventDetailsUseCase? getEventDetailsUseCase;
  final SpeedNetworkingCallCoordinator coordinator;

  final SpeedNetworkingTimerManager _timers = SpeedNetworkingTimerManager();
  final Map<String, PeerProfileEntity> _accumulatedPeers = {};
  final Set<String> _blockedPeerIds = {};
  final List<SpeedNetworkingMatchEntity> _skippedMatchesQueue = [];
  final Set<String> _connectedChannelIds = {};
  final Map<String, DateTime> _debouncedChannelExpirations = {};

  String _eventId = '';
  bool _agoraInitialized = false;
  bool _isLoopedFallbackPreview = false;
  String? _activeAgoraChannelId;
  int? _currentRemoteUid;
  SpeedNetworkingEventEntity? _eventDetails;
  DateTime? _lastEventDetailsFetchAt;
  DateTime? _activeCallStartedAt;
  int _activeCallInitialSeconds = 0;
  int _activeCallTickSeconds = 0;

  SpeedNetworkingBloc({
    required this.joinUseCase,
    required this.heartbeatUseCase,
    required this.nextMatchUseCase,
    required this.leaveUseCase,
    required this.verifyPaymentUseCase,
    required this.getSummaryUseCase,
    required this.submitMatchActionUseCase,
    required this.getBlockedPeersUseCase,
    required this.blockSpeedNetworkingPeerUseCase,
    required this.unblockSpeedNetworkingPeerUseCase,
    this.getEventDetailsUseCase,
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
    on<AcceptMatchedPeer>(_onAcceptMatchedPeer);
    on<DeclineMatchedPeer>(_onDeclineMatchedPeer);
    on<MatchPreviewTimerTicked>(_onMatchPreviewTimerTick);
    on<BlockAndSkipPeer>(_onBlockAndSkipPeer);
    on<UnblockPeerFromMatching>(_onUnblockPeerFromMatching);
    on<SyncBlockedPeers>(_onSyncBlockedPeers);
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
    on<RemoteUserJoined>(_onRemoteUserJoined);
    on<RemoteUserLeft>(_onRemoteUserLeft);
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

  Future<void> _ensureAgoraInitialized(String? appId) async {
    if (_agoraInitialized) return;
    await coordinator.init(
      appId: appId,
      onUserJoined: (uid) => add(RemoteUserJoined(uid)),
      onUserLeft: () => add(const RemoteUserLeft(0)),
      onRemoteVideoMuted: (uid, isMuted) =>
          add(RemoteVideoMutedChanged(uid: uid, isMuted: isMuted)),
    );
    _agoraInitialized = true;
  }

  Future<void> _joinAgoraChannel(SpeedNetworkingMatchEntity m) async {
    if (m.channelId.isEmpty) return;
    if (_activeAgoraChannelId == m.channelId) return;
    await _ensureAgoraInitialized(m.agoraAppId);
    await coordinator.join(m.channelId, m.agoraToken);
    _activeAgoraChannelId = m.channelId;
  }

  Future<void> _leaveAgoraChannel() async {
    _activeAgoraChannelId = null;
    _currentRemoteUid = null;
    _activeCallStartedAt = null;
    _activeCallInitialSeconds = 0;
    _activeCallTickSeconds = 0;
    await coordinator.leave();
  }

  void _finalizeActiveCallDuration(
    SpeedNetworkingInCall cur, {
    bool completedFullRound = false,
  }) {
    final peer = cur.match.peer;
    if (peer == null || peer.id.isEmpty || _blockedPeerIds.contains(peer.id)) {
      return;
    }
    final int measured;
    if (completedFullRound || cur.secondsRemaining <= 1) {
      measured = math.max(_activeCallInitialSeconds, _activeCallTickSeconds);
    } else {
      final elapsedByCountdown =
          (_activeCallInitialSeconds - cur.secondsRemaining)
              .clamp(0, _activeCallInitialSeconds);
      final elapsedByClock = _activeCallStartedAt != null
          ? DateTime.now().difference(_activeCallStartedAt!).inSeconds
          : 0;
      measured = [
        elapsedByCountdown,
        _activeCallTickSeconds,
        elapsedByClock,
        1,
      ].reduce(math.max);
    }
    final existing = _accumulatedPeers[peer.id];
    final totalDuration = math.max(
      existing?.interactionDurationSeconds ?? 0,
      measured,
    );
    _accumulatedPeers[peer.id] = peer.copyWith(
      interactionDurationSeconds: totalDuration,
      p2pLogged: totalDuration >= PeerProfileEntity.minQualifyingCallSeconds,
    );
  }

  Future<void> _onRemoteUserJoined(
    RemoteUserJoined e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _currentRemoteUid = e.uid;
    if (state is SpeedNetworkingMatchPreview) {
      final cur = state as SpeedNetworkingMatchPreview;
      if (cur.isAcceptedByMe) {
        _timers.stopPreviewCountdown();
        if (cur.peer.id.isNotEmpty) {
          _accumulatedPeers[cur.peer.id] = cur.peer;
        }
        if (cur.match.channelId.isNotEmpty) {
          _connectedChannelIds.add(cur.match.channelId);
        }
        await _connectToCall(cur.match, emit, remoteUid: e.uid);
        return;
      }
    }
    if (state is SpeedNetworkingInCall) {
      emit(
        (state as SpeedNetworkingInCall).copyWith(
          remoteUid: e.uid,
          isRemoteVideoMuted: false,
        ),
      );
    }
  }

  Future<void> _onRemoteUserLeft(
    RemoteUserLeft e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _currentRemoteUid = null;
    if (state is SpeedNetworkingMatchPreview) {
      final cur = state as SpeedNetworkingMatchPreview;
      if (cur.isAcceptedByMe) {
        _timers.stopPreviewCountdown();
        _timers.stopAll();
        if (cur.match.channelId.isNotEmpty) {
          _debouncedChannelExpirations[cur.match.channelId] =
              DateTime.now().add(const Duration(seconds: 5));
        }
        if (cur.peer.id.isNotEmpty) {
          _accumulatedPeers.remove(cur.peer.id);
        }
        await _leaveAgoraChannel();
        emit(
          SpeedNetworkingLoading(
            message: '${cur.peer.name} skipped. Finding next peer...',
          ),
        );
        add(const NextMatchRequested());
      }
      return;
    }
    if (state is SpeedNetworkingInCall) {
      _finalizeActiveCallDuration(state as SpeedNetworkingInCall);
      emit(
        (state as SpeedNetworkingInCall).copyWith(
          clearRemoteUid: true,
          isRemoteVideoMuted: false,
        ),
      );
      add(const RoundEnded());
    }
  }

  List<PeerProfileEntity> _buildInteractedPeers(SpeedNetworkingMatchEntity? m) {
    final map = <String, PeerProfileEntity>{};
    for (final p in _accumulatedPeers.values) {
      if (p.id.isNotEmpty && !_blockedPeerIds.contains(p.id)) {
        map[p.id] = p;
      }
    }
    if (m != null) {
      for (final p in m.interactedPeers) {
        if (p.id.isNotEmpty && !_blockedPeerIds.contains(p.id)) {
          map[p.id] = p;
        }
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
    final filteredLocal =
        localPeers.where((p) => !_blockedPeerIds.contains(p.id)).toList();
    emit(
      SpeedNetworkingCompleted(
        eventId: _eventId,
        message: fallbackMessage,
        roundsCompleted:
            initialRounds > 0 ? initialRounds : filteredLocal.length,
        interactedPeers: filteredLocal,
      ),
    );
    try {
      final summary = await getSummaryUseCase(_eventId);
      final mergedPeersMap = <String, PeerProfileEntity>{};
      for (final p in filteredLocal) {
        if (p.id.isNotEmpty && !_blockedPeerIds.contains(p.id)) {
          mergedPeersMap[p.id] = p;
        }
      }
      for (final p in summary.interactedPeers) {
        if (p.id.isNotEmpty && !_blockedPeerIds.contains(p.id)) {
          final existing = mergedPeersMap[p.id];
          if (existing != null &&
              existing.interactionDurationSeconds > 0 &&
              p.interactionDurationSeconds <= 0) {
            mergedPeersMap[p.id] = p.copyWith(
              interactionDurationSeconds: existing.interactionDurationSeconds,
              p2pLogged: existing.p2pLogged,
            );
          } else {
            mergedPeersMap[p.id] = p;
          }
        }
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

  bool _isTerminalEventStatus(SpeedNetworkingEventEntity details) {
    final s = details.status.toLowerCase().trim();
    return s == 'completed' ||
        s == 'ended' ||
        s == 'closed' ||
        s == 'cancelled' ||
        s == 'finished' ||
        s == 'expired' ||
        details.actionButtonType?.toUpperCase() == 'EVENT_CLOSED';
  }

  Future<bool> _isEventEndedNow({SpeedNetworkingMatchEntity? match}) async {
    if (match != null) {
      final st = match.status.toLowerCase().trim();
      final mst = match.matchStatus.toLowerCase().trim();
      final msg = (match.message ?? '').toLowerCase();
      if (st == 'event_ended' ||
          st == 'ended' ||
          st == 'closed' ||
          st == 'expired' ||
          mst == 'event_ended' ||
          mst == 'ended' ||
          msg.contains('event has ended') ||
          msg.contains('time has ended')) {
        return true;
      }
    }

    if (getEventDetailsUseCase != null &&
        _eventId.isNotEmpty &&
        (_eventDetails == null ||
            _lastEventDetailsFetchAt == null ||
            DateTime.now().difference(_lastEventDetailsFetchAt!) >
                const Duration(seconds: 10))) {
      try {
        final refreshed = await getEventDetailsUseCase!(_eventId);
        if (refreshed != null) {
          _eventDetails = refreshed;
        }
        _lastEventDetailsFetchAt = DateTime.now();
      } catch (_) {}
    }

    if (_eventDetails != null) {
      if (_eventDetails!.endDateTime != null) {
        if (_isTerminalEventStatus(_eventDetails!)) return true;
        return !DateTime.now().isBefore(_eventDetails!.endDateTime!);
      }
      return _eventDetails!.isEndedByTimeOrStatus;
    }

    if (match != null && match.hasMetAllPeers) {
      return false;
    }
    return false;
  }

  SpeedNetworkingMatchEntity _resetMatchForPreviewLoop(
    SpeedNetworkingMatchEntity m,
  ) {
    return SpeedNetworkingMatchEntity(
      eventId: m.eventId,
      title: m.title,
      currentRound: m.currentRound,
      totalRounds: m.totalRounds,
      roundDurationSeconds: m.roundDurationSeconds,
      breakDurationSeconds: m.breakDurationSeconds,
      remainingSeconds: m.remainingSeconds,
      channelId: m.channelId,
      agoraToken: m.agoraToken,
      agoraAppId: m.agoraAppId,
      isBreakRound: false,
      isWaiting: false,
      hasMetAllPeers: false,
      completed: false,
      message: m.message,
      peer: m.peer,
      status: 'success',
      requiresPayment: false,
      canJoin: true,
      circleRestricted: false,
      registrationId: m.registrationId,
      razorpayPayload: null,
      interactedPeers: m.interactedPeers,
      matchId: m.matchId,
      matchStatus: 'preview',
      myDecision: 'pending',
      peerDecision: 'pending',
      bothAccepted: false,
      previewDurationSeconds: m.previewDurationSeconds > 0
          ? m.previewDurationSeconds
          : defaultMatchPreviewSeconds,
    );
  }

  void _enqueueSkippedMatch(SpeedNetworkingMatchEntity match) {
    final peerId = match.peer?.id ?? '';
    if (peerId.isEmpty ||
        _blockedPeerIds.contains(peerId) ||
        _accumulatedPeers.containsKey(peerId)) {
      return;
    }
    _skippedMatchesQueue.removeWhere((m) => m.peer?.id == peerId);
    _skippedMatchesQueue.add(_resetMatchForPreviewLoop(match));
  }

  SpeedNetworkingMatchEntity? _dequeueNextSkippedMatch() {
    _skippedMatchesQueue.removeWhere((m) {
      final id = m.peer?.id ?? '';
      return id.isEmpty ||
          _blockedPeerIds.contains(id) ||
          _accumulatedPeers.containsKey(id);
    });
    if (_skippedMatchesQueue.isEmpty) return null;
    return _resetMatchForPreviewLoop(_skippedMatchesQueue.removeAt(0));
  }

  void _enterWaitingRoomForNextPeer(
    Emitter<SpeedNetworkingState> emit, {
    String title = 'Speed Collaboration',
  }) {
    emit(
      SpeedNetworkingWaitingRoom(
        eventId: _eventId,
        title: title.isNotEmpty ? title : 'Speed Collaboration',
        activeAttendeesCount: 0,
        message: 'Looking for new peers to join this Speed Collaboration...',
      ),
    );
    _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
  }

  Future<void> _onJoin(
    JoinSpeedNetworkingSession e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _eventId = e.eventId;
    _accumulatedPeers.clear();
    _skippedMatchesQueue.clear();
    _connectedChannelIds.clear();
    _debouncedChannelExpirations.clear();
    _currentRemoteUid = null;
    _activeAgoraChannelId = null;
    _isLoopedFallbackPreview = false;
    _eventDetails = null;
    _lastEventDetailsFetchAt = null;
    _activeCallStartedAt = null;
    _activeCallInitialSeconds = 0;
    _activeCallTickSeconds = 0;

    emit(const SpeedNetworkingLoading(message: 'Joining Speed Collaboration...'));
    try {
      try {
        final blocked = await getBlockedPeersUseCase();
        _blockedPeerIds
          ..clear()
          ..addAll(blocked.map((p) => p.id).where((id) => id.isNotEmpty));
      } catch (_) {}

      if (getEventDetailsUseCase != null && e.eventId.isNotEmpty) {
        try {
          _eventDetails = await getEventDetailsUseCase!(e.eventId);
          _lastEventDetailsFetchAt = DateTime.now();
        } catch (_) {}
      }

      await AgoraRtcService.requestPermissions();
      final match = await joinUseCase(e.eventId);
      await _ensureAgoraInitialized(match.agoraAppId);
      await _handleMatch(match, emit);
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
    Emitter<SpeedNetworkingState> emit, {
    bool fromSkippedLoop = false,
  }) async {
    _timers.stopAll();
    _isLoopedFallbackPreview = fromSkippedLoop;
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
          message: m.message ?? 'Access restricted',
          isCircleRestricted: m.circleRestricted,
        ),
      );
      return;
    }
    if (m.completed || m.hasMetAllPeers) {
      await _leaveAgoraChannel();
      final eventEnded = await _isEventEndedNow(match: m);
      if (!eventEnded) {
        if (!fromSkippedLoop) {
          final looped = _dequeueNextSkippedMatch();
          if (looped != null) {
            await _handleMatch(looped, emit, fromSkippedLoop: true);
            return;
          }
        }
        _enterWaitingRoomForNextPeer(emit, title: m.title);
        return;
      }
      final localPeers = _buildInteractedPeers(m);
      final initialRounds = m.currentRound > 0
          ? m.currentRound
          : localPeers.length;
      await _emitCompletedWithSummary(
        emit,
        fallbackMessage: m.message ?? 'Speed Collaboration has concluded.',
        initialRounds: initialRounds,
        localPeers: localPeers,
      );
      return;
    }
    if (!m.isWaiting && !m.isBreakRound && m.channelId.isNotEmpty) {
      if (m.peer != null && m.peer!.id.isNotEmpty) {
        final peerId = m.peer!.id;
        final debouncedUntil = _debouncedChannelExpirations[m.channelId];
        final isDebounced =
            !fromSkippedLoop &&
            debouncedUntil != null &&
            DateTime.now().isBefore(debouncedUntil);

        if (_blockedPeerIds.contains(peerId) || isDebounced) {
          if (_blockedPeerIds.contains(peerId)) {
            unawaited(
              submitMatchActionUseCase(
                eventId: _eventId,
                action: 'block',
                peerId: peerId,
                channelId: m.channelId,
                matchId: m.matchId,
              ),
            );
          }
          await _leaveAgoraChannel();
          final looped = _dequeueNextSkippedMatch();
          if (looped != null) {
            await _handleMatch(looped, emit, fromSkippedLoop: true);
            return;
          }
          _enterWaitingRoomForNextPeer(emit, title: m.title);
          return;
        }

        if (_accumulatedPeers.containsKey(peerId) &&
            !_connectedChannelIds.contains(m.channelId)) {
          await _leaveAgoraChannel();
          _enterWaitingRoomForNextPeer(emit, title: m.title);
          return;
        }

        if (m.bothAccepted ||
            m.matchStatus == 'in_call' ||
            m.matchStatus == 'connected' ||
            _connectedChannelIds.contains(m.channelId)) {
          _isLoopedFallbackPreview = false;
          _accumulatedPeers[peerId] = m.peer!;
          _connectedChannelIds.add(m.channelId);
          await _connectToCall(m, emit, remoteUid: _currentRemoteUid);
          return;
        }

        await _leaveAgoraChannel();
        _skippedMatchesQueue.removeWhere((x) => x.peer?.id == peerId);
        final previewDuration = m.previewDurationSeconds > 0
            ? m.previewDurationSeconds
            : defaultMatchPreviewSeconds;
        emit(
          SpeedNetworkingMatchPreview(
            eventId: _eventId,
            match: m,
            peer: m.peer!,
            secondsRemaining: previewDuration,
            isAcceptedByMe: m.myDecision == 'accepted',
            peerAccepted: m.peerDecision == 'accepted',
          ),
        );
        _timers.startPreviewCountdown(
          () => add(const MatchPreviewTimerTicked()),
        );
        _timers.startHeartbeat(
          () => add(const HeartbeatTriggered()),
          intervalSeconds: 1,
        );
        if (m.myDecision == 'accepted') {
          try {
            await _joinAgoraChannel(m);
          } catch (_) {}
        }
        return;
      }

      await _connectToCall(m, emit, remoteUid: _currentRemoteUid);
      return;
    }

    await _leaveAgoraChannel();
    if (!m.isBreakRound && !fromSkippedLoop) {
      final eventEnded = await _isEventEndedNow(match: m);
      if (!eventEnded) {
        final looped = _dequeueNextSkippedMatch();
        if (looped != null) {
          await _handleMatch(looped, emit, fromSkippedLoop: true);
          return;
        }
      }
    }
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
    _timers.startHeartbeat(
      () => add(const HeartbeatTriggered()),
      fireImmediately: true,
    );
  }

  Future<void> _connectToCall(
    SpeedNetworkingMatchEntity m,
    Emitter<SpeedNetworkingState> emit, {
    int? remoteUid,
  }) async {
    _timers.stopAll();
    final s = m.remainingSeconds > 0
        ? m.remainingSeconds
        : (m.roundDurationSeconds > 0 ? m.roundDurationSeconds : 180);
    _activeCallStartedAt = DateTime.now();
    _activeCallInitialSeconds = s;
    _activeCallTickSeconds = 0;
    if (m.peer != null &&
        m.peer!.id.isNotEmpty &&
        !_blockedPeerIds.contains(m.peer!.id)) {
      final prevDuration = math.max(
        _accumulatedPeers[m.peer!.id]?.interactionDurationSeconds ?? 0,
        m.peer!.interactionDurationSeconds,
      );
      _accumulatedPeers[m.peer!.id] = m.peer!.copyWith(
        interactionDurationSeconds: math.max(1, prevDuration),
        p2pLogged: prevDuration >= PeerProfileEntity.minQualifyingCallSeconds,
      );
    }
    if (m.channelId.isNotEmpty) {
      _connectedChannelIds.add(m.channelId);
    }
    emit(
      SpeedNetworkingInCall(
        eventId: _eventId,
        match: m,
        secondsRemaining: s,
        remoteUid: remoteUid ?? _currentRemoteUid,
      ),
    );
    _timers.startCallCountdown(() => add(const CallTimerTicked()));
    _timers.startCallSync(() => add(const InCallSyncTriggered()));
    try {
      await _joinAgoraChannel(m);
    } catch (_) {}
  }

  bool _isMatchEndedOrSkippedByPeer(SpeedNetworkingMatchEntity m) =>
      m.isWaiting ||
      m.matchStatus == 'skipped' ||
      m.matchStatus == 'blocked' ||
      m.matchStatus == 'declined' ||
      m.matchStatus == 'cancelled' ||
      m.peerDecision == 'skip' ||
      m.peerDecision == 'block';

  Future<void> _handleSkippedPreviewMatch(
    SpeedNetworkingMatchPreview cur,
    Emitter<SpeedNetworkingState> emit, {
    bool isBlocked = false,
  }) async {
    _timers.stopPreviewCountdown();
    _timers.stopAll();
    _isLoopedFallbackPreview = false;
    if (cur.match.channelId.isNotEmpty) {
      _debouncedChannelExpirations[cur.match.channelId] =
          DateTime.now().add(const Duration(seconds: 5));
    }
    if (cur.peer.id.isNotEmpty) {
      _accumulatedPeers.remove(cur.peer.id);
      if (!isBlocked) {
        _enqueueSkippedMatch(cur.match);
      }
    }
    await _leaveAgoraChannel();
    emit(
      SpeedNetworkingLoading(
        message: '${cur.peer.name} skipped. Finding next peer...',
      ),
    );
    add(const NextMatchRequested());
  }

  Future<void> _onAcceptMatchedPeer(
    AcceptMatchedPeer e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingMatchPreview) return;
    final cur = state as SpeedNetworkingMatchPreview;
    if (cur.isAcceptedByMe) return;

    _isLoopedFallbackPreview = false;
    emit(cur.copyWith(isAcceptedByMe: true));

    final updatedMatch = await submitMatchActionUseCase(
      eventId: _eventId,
      action: 'connect',
      peerId: cur.peer.id,
      channelId: cur.match.channelId,
      matchId: cur.match.matchId,
    );

    if (state is! SpeedNetworkingMatchPreview) return;
    final latest = state as SpeedNetworkingMatchPreview;
    if (latest.match.channelId != cur.match.channelId) return;

    if (updatedMatch != null) {
      if (updatedMatch.completed || updatedMatch.hasMetAllPeers) {
        _timers.stopPreviewCountdown();
        await _leaveAgoraChannel();
        await _handleMatch(updatedMatch, emit);
        return;
      }
      if (_isMatchEndedOrSkippedByPeer(updatedMatch)) {
        final peerBlocked =
            updatedMatch.matchStatus == 'blocked' ||
            updatedMatch.peerDecision == 'block';
        await _handleSkippedPreviewMatch(cur, emit, isBlocked: peerBlocked);
        return;
      }
      if (updatedMatch.bothAccepted ||
          updatedMatch.matchStatus == 'in_call' ||
          updatedMatch.matchStatus == 'connected') {
        _timers.stopPreviewCountdown();
        await _connectToCall(updatedMatch, emit, remoteUid: _currentRemoteUid);
        return;
      }
      if (updatedMatch.peerDecision == 'accepted') {
        emit(latest.copyWith(peerAccepted: true, match: updatedMatch));
      }
    }

    try {
      await _joinAgoraChannel(cur.match);
    } catch (_) {}

    if (state is SpeedNetworkingMatchPreview && _currentRemoteUid != null) {
      final afterJoin = state as SpeedNetworkingMatchPreview;
      if (afterJoin.isAcceptedByMe &&
          afterJoin.match.channelId == cur.match.channelId) {
        _timers.stopPreviewCountdown();
        await _connectToCall(
          afterJoin.match,
          emit,
          remoteUid: _currentRemoteUid,
        );
      }
    }
  }

  Future<void> _onDeclineMatchedPeer(
    DeclineMatchedPeer e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingMatchPreview) return;
    final cur = state as SpeedNetworkingMatchPreview;
    _timers.stopPreviewCountdown();
    _timers.stopAll();
    _isLoopedFallbackPreview = false;
    if (cur.peer.id.isNotEmpty) {
      _accumulatedPeers.remove(cur.peer.id);
      _enqueueSkippedMatch(cur.match);
    }
    if (cur.isAcceptedByMe || _activeAgoraChannelId != null) {
      await _leaveAgoraChannel();
    }
    emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));

    final actionResult = await submitMatchActionUseCase(
      eventId: _eventId,
      action: 'skip',
      peerId: cur.peer.id,
      channelId: cur.match.channelId,
      matchId: cur.match.matchId,
    );

    if (actionResult != null &&
        !actionResult.isWaiting &&
        !actionResult.completed &&
        !actionResult.hasMetAllPeers &&
        actionResult.channelId.isNotEmpty &&
        actionResult.channelId != cur.match.channelId &&
        !(actionResult.peer != null &&
            _blockedPeerIds.contains(actionResult.peer!.id))) {
      await _handleMatch(actionResult, emit);
      return;
    }
    add(const NextMatchRequested());
  }

  Future<void> _onMatchPreviewTimerTick(
    MatchPreviewTimerTicked e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingMatchPreview) return;
    final cur = state as SpeedNetworkingMatchPreview;
    if (cur.secondsRemaining > 1) {
      emit(cur.copyWith(secondsRemaining: cur.secondsRemaining - 1));
      return;
    }

    _timers.stopPreviewCountdown();
    _timers.stopAll();
    _isLoopedFallbackPreview = false;
    final alreadyAccepted = cur.isAcceptedByMe;
    emit(cur.copyWith(secondsRemaining: 0, isAcceptedByMe: true));

    SpeedNetworkingMatchEntity? actionResult;
    if (!alreadyAccepted) {
      actionResult = await submitMatchActionUseCase(
        eventId: _eventId,
        action: 'connect',
        peerId: cur.peer.id,
        channelId: cur.match.channelId,
        matchId: cur.match.matchId,
      );
    }

    if (state is! SpeedNetworkingMatchPreview) return;
    final latest = state as SpeedNetworkingMatchPreview;
    if (latest.match.channelId != cur.match.channelId) return;

    if (actionResult != null) {
      if (actionResult.completed || actionResult.hasMetAllPeers) {
        await _leaveAgoraChannel();
        await _handleMatch(actionResult, emit);
        return;
      }
      if (_isMatchEndedOrSkippedByPeer(actionResult)) {
        final peerBlocked =
            actionResult.matchStatus == 'blocked' ||
            actionResult.peerDecision == 'block';
        await _handleSkippedPreviewMatch(cur, emit, isBlocked: peerBlocked);
        return;
      }
    }

    await _connectToCall(
      actionResult ?? latest.match,
      emit,
      remoteUid: _currentRemoteUid,
    );
  }

  Future<void> _onBlockAndSkipPeer(
    BlockAndSkipPeer e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    String? channelId;
    String? matchId;
    if (state is SpeedNetworkingMatchPreview) {
      final cur = state as SpeedNetworkingMatchPreview;
      channelId = cur.match.channelId;
      matchId = cur.match.matchId;
    } else if (state is SpeedNetworkingInCall) {
      final cur = state as SpeedNetworkingInCall;
      channelId = cur.match.channelId;
      matchId = cur.match.matchId;
    }

    _timers.stopPreviewCountdown();
    _timers.stopAll();
    _isLoopedFallbackPreview = false;
    await _leaveAgoraChannel();

    if (e.peer.id.isNotEmpty) {
      _blockedPeerIds.add(e.peer.id);
      _accumulatedPeers.remove(e.peer.id);
      _skippedMatchesQueue.removeWhere((m) => m.peer?.id == e.peer.id);
      if (channelId != null && channelId.isNotEmpty) {
        _debouncedChannelExpirations[channelId] =
            DateTime.now().add(const Duration(seconds: 10));
      }
      try {
        await blockSpeedNetworkingPeerUseCase(
          peerId: e.peer.id,
          eventId: _eventId,
          reason: e.reason,
          peerProfile: e.peer,
        );
      } catch (_) {}
      await submitMatchActionUseCase(
        eventId: _eventId,
        action: 'block',
        peerId: e.peer.id,
        channelId: channelId,
        matchId: matchId,
        reason: e.reason,
      );
    }

    emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
    add(const NextMatchRequested());
  }

  Future<void> _onUnblockPeerFromMatching(
    UnblockPeerFromMatching e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _blockedPeerIds.remove(e.peerId);
    try {
      await unblockSpeedNetworkingPeerUseCase(e.peerId);
    } catch (_) {}
  }

  Future<void> _onSyncBlockedPeers(
    SyncBlockedPeers e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    try {
      final blocked = await getBlockedPeersUseCase();
      _blockedPeerIds
        ..clear()
        ..addAll(blocked.map((p) => p.id).where((id) => id.isNotEmpty));
    } catch (_) {}

    _skippedMatchesQueue.removeWhere(
      (m) => m.peer == null || _blockedPeerIds.contains(m.peer!.id),
    );
    _accumulatedPeers.removeWhere((id, _) => _blockedPeerIds.contains(id));

    if (state is SpeedNetworkingMatchPreview) {
      final cur = state as SpeedNetworkingMatchPreview;
      if (_blockedPeerIds.contains(cur.peer.id)) {
        add(const NextMatchRequested());
      }
    }
  }

  Future<void> _onHeartbeat(
    HeartbeatTriggered e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is SpeedNetworkingWaitingRoom) {
      try {
        final hb = await heartbeatUseCase(_eventId, userStatus: 'waiting');
        if (state is! SpeedNetworkingWaitingRoom) return;
        final cur = state as SpeedNetworkingWaitingRoom;
        final m = hb.match;

        if (await _isEventEndedNow(match: m)) {
          _timers.stopAll();
          final localPeers = _buildInteractedPeers(m);
          await _emitCompletedWithSummary(
            emit,
            fallbackMessage:
                'All Speed Collaboration rounds have concluded. Great conversations and connections made!',
            initialRounds: localPeers.length,
            localPeers: localPeers,
          );
          return;
        }

        final peerId = m?.peer?.id ?? '';
        final isEligibleNewMatch =
            hb.hasActiveMatch &&
            m != null &&
            !m.isWaiting &&
            !m.isBreakRound &&
            !m.completed &&
            !m.hasMetAllPeers &&
            m.channelId.isNotEmpty &&
            (peerId.isEmpty ||
                (!_accumulatedPeers.containsKey(peerId) &&
                    !_blockedPeerIds.contains(peerId)));

        if (isEligibleNewMatch) {
          await _handleMatch(m, emit);
        } else {
          final looped = _dequeueNextSkippedMatch();
          if (looped != null) {
            await _handleMatch(looped, emit, fromSkippedLoop: true);
            return;
          }
          emit(
            SpeedNetworkingWaitingRoom(
              eventId: cur.eventId,
              title: cur.title,
              activeAttendeesCount: hb.activeAttendeesCount,
              message:
                  'Looking for new peers to join this Speed Collaboration...',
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
        if (state is! SpeedNetworkingOnBreak) return;
        final m = hb.match;
        if (await _isEventEndedNow(match: m)) {
          _timers.stopAll();
          final localPeers = _buildInteractedPeers(m);
          await _emitCompletedWithSummary(
            emit,
            fallbackMessage:
                'All Speed Collaboration rounds have concluded. Great conversations and connections made!',
            initialRounds: localPeers.length,
            localPeers: localPeers,
          );
          return;
        }
        final peerId = m?.peer?.id ?? '';
        final isEligibleIncoming =
            hb.hasActiveMatch &&
            m != null &&
            !m.isWaiting &&
            !m.isBreakRound &&
            !m.completed &&
            !m.hasMetAllPeers &&
            (peerId.isEmpty ||
                (!_accumulatedPeers.containsKey(peerId) &&
                    !_blockedPeerIds.contains(peerId)));
        if (isEligibleIncoming) {
          emit(
            cur.copyWith(
              incomingMatch: m,
              incomingPeer: m.peer ?? hb.incomingMatchPeer,
            ),
          );
        } else if (hb.incomingMatchPeer != null &&
            !_accumulatedPeers.containsKey(hb.incomingMatchPeer!.id) &&
            !_blockedPeerIds.contains(hb.incomingMatchPeer!.id)) {
          emit(cur.copyWith(incomingPeer: hb.incomingMatchPeer));
        }
      } catch (_) {}
    } else if (state is SpeedNetworkingMatchPreview) {
      final cur = state as SpeedNetworkingMatchPreview;
      try {
        final hb = await heartbeatUseCase(
          _eventId,
          userStatus: cur.isAcceptedByMe ? 'accepted' : 'preview',
        );
        if (state is! SpeedNetworkingMatchPreview) return;
        final latest = state as SpeedNetworkingMatchPreview;
        if (latest.match.channelId != cur.match.channelId) return;

        if (hb.match != null &&
            (hb.match!.completed || hb.match!.hasMetAllPeers)) {
          if (await _isEventEndedNow(match: hb.match)) {
            _timers.stopPreviewCountdown();
            await _leaveAgoraChannel();
            await _handleMatch(hb.match!, emit);
            return;
          }
        }

        final m = hb.match;
        if (_isLoopedFallbackPreview && !latest.isAcceptedByMe) {
          if (await _isEventEndedNow(match: m)) {
            _timers.stopPreviewCountdown();
            await _leaveAgoraChannel();
            final localPeers = _buildInteractedPeers(m);
            await _emitCompletedWithSummary(
              emit,
              fallbackMessage:
                  'All Speed Collaboration rounds have concluded. Great conversations and connections made!',
              initialRounds: localPeers.length,
              localPeers: localPeers,
            );
            return;
          }
          if (hb.hasActiveMatch &&
              m != null &&
              !m.isWaiting &&
              !m.isBreakRound &&
              !m.completed &&
              !m.hasMetAllPeers &&
              m.channelId.isNotEmpty &&
              m.channelId != cur.match.channelId &&
              !(m.peer != null && _blockedPeerIds.contains(m.peer!.id))) {
            await _handleMatch(m, emit);
          }
          return;
        }

        if (m != null &&
            !m.isWaiting &&
            !m.isBreakRound &&
            m.channelId == cur.match.channelId &&
            m.matchStatus != 'skipped' &&
            m.matchStatus != 'blocked' &&
            m.matchStatus != 'declined' &&
            m.matchStatus != 'cancelled' &&
            m.peerDecision != 'skip' &&
            m.peerDecision != 'block') {
          if (latest.isAcceptedByMe &&
              (m.bothAccepted ||
                  m.matchStatus == 'in_call' ||
                  m.matchStatus == 'connected')) {
            _timers.stopPreviewCountdown();
            await _connectToCall(m, emit, remoteUid: _currentRemoteUid);
            return;
          }
          if (m.peerDecision == 'accepted' && !latest.peerAccepted) {
            emit(latest.copyWith(peerAccepted: true, match: m));
          }
          return;
        }

        final matchIsGone = !hb.hasActiveMatch ||
            m == null ||
            m.isWaiting ||
            m.isBreakRound ||
            m.channelId.isEmpty ||
            m.channelId != cur.match.channelId ||
            m.matchStatus == 'skipped' ||
            m.matchStatus == 'blocked' ||
            m.matchStatus == 'declined' ||
            m.matchStatus == 'cancelled' ||
            m.peerDecision == 'skip' ||
            m.peerDecision == 'block';

        if (matchIsGone) {
          _timers.stopPreviewCountdown();
          _timers.stopAll();
          await _leaveAgoraChannel();
          if (cur.match.channelId.isNotEmpty) {
            _debouncedChannelExpirations[cur.match.channelId] =
                DateTime.now().add(const Duration(seconds: 5));
          }
          final peerBlocked =
              m?.matchStatus == 'blocked' || m?.peerDecision == 'block';
          if (cur.peer.id.isNotEmpty) {
            _accumulatedPeers.remove(cur.peer.id);
            if (!peerBlocked &&
                (m?.matchStatus == 'skipped' || m?.peerDecision == 'skip')) {
              _enqueueSkippedMatch(cur.match);
            }
          }
          if (m != null &&
              !m.isWaiting &&
              !m.isBreakRound &&
              m.channelId.isNotEmpty &&
              m.channelId != cur.match.channelId) {
            await _handleMatch(m, emit);
          } else {
            emit(
              SpeedNetworkingLoading(
                message: '${cur.peer.name} skipped. Finding next peer...',
              ),
            );
            add(const NextMatchRequested());
          }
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
    _finalizeActiveCallDuration(cur, completedFullRound: cur.secondsRemaining <= 1);
    _timers.stopAll();
    if (cur.match.channelId.isNotEmpty) {
      _connectedChannelIds.remove(cur.match.channelId);
    }
    await _leaveAgoraChannel();

    final allPeers = _buildInteractedPeers(cur.match);
    final completedRoundNumber = cur.match.currentRound > 0
        ? cur.match.currentRound
        : allPeers.length;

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
    await _leaveAgoraChannel();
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
        if (!m.isWaiting &&
            !m.isBreakRound &&
            !m.completed &&
            !m.hasMetAllPeers &&
            m.channelId.isNotEmpty &&
            m.channelId != cur.match.channelId) {
          await _handleMatch(m, emit);
          return;
        }

        final eventEnded = await _isEventEndedNow(match: m);
        if (m.isBreakRound ||
            (m.remainingSeconds <= 0 && cur.secondsRemaining <= 3) ||
            eventEnded) {
          await _onRoundEnded(const RoundEnded(), emit);
          return;
        }
      }
    } catch (_) {}
  }

  void _onTimerTick(CallTimerTicked e, Emitter<SpeedNetworkingState> emit) {
    if (state is! SpeedNetworkingInCall) return;
    final cur = state as SpeedNetworkingInCall;
    _activeCallTickSeconds++;
    if (cur.secondsRemaining > 1) {
      emit(cur.copyWith(secondsRemaining: cur.secondsRemaining - 1));
    } else {
      _activeCallTickSeconds = math.max(
        _activeCallTickSeconds,
        _activeCallInitialSeconds,
      );
      add(const RoundEnded());
    }
  }

  Future<void> _onNextMatch(
    NextMatchRequested e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _timers.stopAll();
    await _leaveAgoraChannel();
    emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
    try {
      final nextMatch = await nextMatchUseCase(_eventId);
      await _handleMatch(nextMatch, emit);
    } catch (err) {
      final eventEnded = await _isEventEndedNow();
      final localPeers = _buildInteractedPeers(null);
      if (eventEnded) {
        if (localPeers.isNotEmpty) {
          await _emitCompletedWithSummary(
            emit,
            fallbackMessage:
                'All Speed Collaboration rounds have concluded. Great conversations and connections made!',
            initialRounds: localPeers.length,
            localPeers: localPeers,
          );
        } else {
          emit(
            SpeedNetworkingCompleted(
              eventId: _eventId,
              message: 'This Speed Collaboration event has concluded.',
              roundsCompleted: 0,
              interactedPeers: const [],
            ),
          );
        }
        return;
      }

      final isNoMatchError =
          (err is DioException && err.response?.statusCode == 404) ||
          err.toString().toLowerCase().contains('no available') ||
          err.toString().toLowerCase().contains('no peer') ||
          err.toString().toLowerCase().contains('no match');
      if (isNoMatchError) {
        final looped = _dequeueNextSkippedMatch();
        if (looped != null) {
          await _handleMatch(looped, emit, fromSkippedLoop: true);
          return;
        }
        _enterWaitingRoomForNextPeer(emit);
      } else if (localPeers.isNotEmpty) {
        _enterWaitingRoomForNextPeer(emit);
      } else {
        emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
      }
    }
  }

  Future<void> _onLeave(
    LeaveSpeedNetworkingSession e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is SpeedNetworkingInCall) {
      _finalizeActiveCallDuration(state as SpeedNetworkingInCall);
    }
    _timers.stopAll();
    _skippedMatchesQueue.clear();
    _isLoopedFallbackPreview = false;
    await _leaveAgoraChannel();
    try {
      await leaveUseCase(_eventId);
    } catch (_) {}
    final localPeers = _buildInteractedPeers(null);
    if (localPeers.isEmpty) {
      emit(const SpeedNetworkingInitial());
      return;
    }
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
