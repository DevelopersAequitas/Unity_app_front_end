import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/entities/speed_networking_match_entity.dart';
import '../../domain/usecases/block_speed_networking_peer_usecase.dart';
import '../../domain/usecases/get_next_speed_networking_match_usecase.dart';
import '../../domain/usecases/get_speed_networking_blocked_peers_usecase.dart';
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
  final SpeedNetworkingCallCoordinator coordinator;

  final SpeedNetworkingTimerManager _timers = SpeedNetworkingTimerManager();
  final Map<String, PeerProfileEntity> _accumulatedPeers = {};
  final Set<String> _blockedPeerIds = {};
  final Set<String> _skippedPeerIdsThisSession = {};
  final Set<String> _connectedChannelIds = {};
  final Map<String, DateTime> _debouncedChannelExpirations = {};

  String _eventId = '';
  bool _agoraInitialized = false;
  String? _activeAgoraChannelId;
  int? _currentRemoteUid;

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
    await coordinator.leave();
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
          mergedPeersMap[p.id] = p;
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

  Future<void> _onJoin(
    JoinSpeedNetworkingSession e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _eventId = e.eventId;
    _accumulatedPeers.clear();
    _skippedPeerIdsThisSession.clear();
    _connectedChannelIds.clear();
    _debouncedChannelExpirations.clear();
    _currentRemoteUid = null;
    _activeAgoraChannelId = null;

    emit(const SpeedNetworkingLoading(message: 'Joining session...'));
    try {
      try {
        final blocked = await getBlockedPeersUseCase();
        _blockedPeerIds
          ..clear()
          ..addAll(blocked.map((p) => p.id).where((id) => id.isNotEmpty));
      } catch (_) {}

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
      await _leaveAgoraChannel();
      final localPeers = _buildInteractedPeers(m);
      if (localPeers.isEmpty && m.currentRound <= 0) {
        emit(
          SpeedNetworkingWaitingRoom(
            eventId: _eventId,
            title: m.title.isNotEmpty ? m.title : 'Speed Collaboration',
            activeAttendeesCount: 0,
            message: m.message?.isNotEmpty == true
                ? m.message!
                : 'Waiting for available peers to join...',
          ),
        );
        _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
        return;
      }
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
        final peerId = m.peer!.id;
        final debouncedUntil = _debouncedChannelExpirations[m.channelId];
        final isDebounced =
            debouncedUntil != null && DateTime.now().isBefore(debouncedUntil);

        if (_blockedPeerIds.contains(peerId) ||
            _skippedPeerIdsThisSession.contains(peerId) ||
            isDebounced) {
          unawaited(
            submitMatchActionUseCase(
              eventId: _eventId,
              action: _blockedPeerIds.contains(peerId) ? 'block' : 'skip',
              peerId: peerId,
              channelId: m.channelId,
              matchId: m.matchId,
            ),
          );
          await _leaveAgoraChannel();
          emit(
            SpeedNetworkingWaitingRoom(
              eventId: _eventId,
              title: m.title,
              activeAttendeesCount: 0,
              message: 'Looking for an available peer...',
            ),
          );
          _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
          return;
        }

        if (m.bothAccepted ||
            m.matchStatus == 'in_call' ||
            m.matchStatus == 'connected' ||
            _connectedChannelIds.contains(m.channelId)) {
          _accumulatedPeers[peerId] = m.peer!;
          _connectedChannelIds.add(m.channelId);
          await _connectToCall(m, emit, remoteUid: _currentRemoteUid);
          return;
        }

        await _leaveAgoraChannel();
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
    if (m.peer != null &&
        m.peer!.id.isNotEmpty &&
        !_blockedPeerIds.contains(m.peer!.id)) {
      _accumulatedPeers[m.peer!.id] = m.peer!;
    }
    if (m.channelId.isNotEmpty) {
      _connectedChannelIds.add(m.channelId);
    }
    final s = m.remainingSeconds > 0
        ? m.remainingSeconds
        : (m.roundDurationSeconds > 0 ? m.roundDurationSeconds : 180);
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

  Future<void> _onAcceptMatchedPeer(
    AcceptMatchedPeer e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is! SpeedNetworkingMatchPreview) return;
    final cur = state as SpeedNetworkingMatchPreview;
    if (cur.isAcceptedByMe) return;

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
      if (updatedMatch.isWaiting ||
          updatedMatch.matchStatus == 'skipped' ||
          updatedMatch.matchStatus == 'blocked' ||
          updatedMatch.peerDecision == 'skip' ||
          updatedMatch.peerDecision == 'block') {
        _timers.stopPreviewCountdown();
        _timers.stopAll();
        if (cur.match.channelId.isNotEmpty) {
          _debouncedChannelExpirations[cur.match.channelId] =
              DateTime.now().add(const Duration(seconds: 5));
        }
        await _leaveAgoraChannel();
        emit(
          SpeedNetworkingLoading(
            message: '${cur.peer.name} skipped. Finding next peer...',
          ),
        );
        add(const NextMatchRequested());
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
    if (cur.peer.id.isNotEmpty) {
      _skippedPeerIdsThisSession.add(cur.peer.id);
      _accumulatedPeers.remove(cur.peer.id);
    }
    if (cur.match.channelId.isNotEmpty) {
      _debouncedChannelExpirations[cur.match.channelId] =
          DateTime.now().add(const Duration(seconds: 5));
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
        actionResult.channelId.isNotEmpty &&
        actionResult.channelId != cur.match.channelId) {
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
    } else {
      _timers.stopPreviewCountdown();
      _timers.stopAll();
      if (cur.match.channelId.isNotEmpty) {
        _debouncedChannelExpirations[cur.match.channelId] =
            DateTime.now().add(const Duration(seconds: 5));
      }
      if (cur.peer.id.isNotEmpty) {
        _accumulatedPeers.remove(cur.peer.id);
      }
      if (cur.isAcceptedByMe || _activeAgoraChannelId != null) {
        await _leaveAgoraChannel();
      }
      emit(const SpeedNetworkingLoading(message: 'Finding next peer...'));
      await submitMatchActionUseCase(
        eventId: _eventId,
        action: 'skip',
        peerId: cur.peer.id,
        channelId: cur.match.channelId,
        matchId: cur.match.matchId,
      );
      add(const NextMatchRequested());
    }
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
    await _leaveAgoraChannel();

    if (e.peer.id.isNotEmpty) {
      _blockedPeerIds.add(e.peer.id);
      _accumulatedPeers.remove(e.peer.id);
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

  Future<void> _onHeartbeat(
    HeartbeatTriggered e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    if (state is SpeedNetworkingWaitingRoom) {
      try {
        final hb = await heartbeatUseCase(_eventId, userStatus: 'waiting');
        if (state is! SpeedNetworkingWaitingRoom) return;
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
        if (state is! SpeedNetworkingOnBreak) return;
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
          _timers.stopPreviewCountdown();
          await _leaveAgoraChannel();
          await _handleMatch(hb.match!, emit);
          return;
        }

        final m = hb.match;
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
          if (cur.peer.id.isNotEmpty) {
            _accumulatedPeers.remove(cur.peer.id);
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
    _timers.stopAll();
    await _leaveAgoraChannel();

    if (cur.match.peer != null &&
        cur.match.peer!.id.isNotEmpty &&
        !_blockedPeerIds.contains(cur.match.peer!.id)) {
      _accumulatedPeers[cur.match.peer!.id] = cur.match.peer!;
    }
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
    await _leaveAgoraChannel();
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
        final isNoMatchError =
            (err is DioException && err.response?.statusCode == 404) ||
            err.toString().toLowerCase().contains('no available') ||
            err.toString().toLowerCase().contains('no peer') ||
            err.toString().toLowerCase().contains('no match');
        if (isNoMatchError) {
          emit(
            SpeedNetworkingWaitingRoom(
              eventId: _eventId,
              title: 'Speed Collaboration',
              activeAttendeesCount: 0,
              message: 'Looking for available peers...',
            ),
          );
          _timers.startHeartbeat(() => add(const HeartbeatTriggered()));
        } else {
          emit(SpeedNetworkingError(message: err.toString(), eventId: _eventId));
        }
      }
    }
  }

  Future<void> _onLeave(
    LeaveSpeedNetworkingSession e,
    Emitter<SpeedNetworkingState> emit,
  ) async {
    _timers.stopAll();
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
