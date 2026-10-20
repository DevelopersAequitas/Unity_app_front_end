import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/services/agora_rtc_service.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/features/events/domain/entities/speed_networking_match_entity.dart';
import 'package:unity_app/features/events/presentation/bloc/speed_networking_bloc.dart';
import 'package:unity_app/features/events/presentation/bloc/speed_networking_event.dart';
import 'package:unity_app/features/events/presentation/bloc/speed_networking_state.dart';
import 'speed_networking_active_viewport.dart';
import 'speed_networking_break_view.dart';
import 'speed_networking_lounge_view.dart';

class SpeedNetworkingCallBody extends StatefulWidget {
  final String eventId;
  final String fallbackChannelId;
  final String? fallbackToken;
  final int fallbackDuration;

  const SpeedNetworkingCallBody({
    super.key,
    required this.eventId,
    required this.fallbackChannelId,
    required this.fallbackToken,
    required this.fallbackDuration,
  });

  @override
  State<SpeedNetworkingCallBody> createState() => _SpeedNetworkingCallBodyState();
}

class _SpeedNetworkingCallBodyState extends State<SpeedNetworkingCallBody> {
  final AgoraRtcService _agoraService = AgoraRtcService();
  String? _joinedChannelId, _rtcStatusMessage, _activeMatchKey;
  int? _localUid, _remoteUid;
  bool _isEngineReady = false, _isMicMuted = false, _isVideoDisabled = false;
  bool _isSpeakerphone = true;
  AudioRoute _audioRoute = AudioRoute.routeSpeakerphone;
  SpeedNetworkingPeerEntity? _currentPeer;
  SpeedNetworkingPeerEntity? _lastMetPeer;
  final Set<String> _seenPeerIds = <String>{};
  late int _remainingSeconds;
  Timer? _countdownTimer, _heartbeatTimer;
  Future<void>? _initFuture;
  int _currentHeartbeatInterval = 4;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.fallbackDuration;
    _ensureAgoraInitialized();
    _startHeartbeat(intervalSeconds: 3);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<SpeedNetworkingBloc>().state;
      if (state is SpeedNetworkingSuccess) _handleSuccessState(state);
    });
  }

  Future<void> _ensureAgoraInitialized() {
    _initFuture ??= _initAgoraEngine();
    return _initFuture!;
  }

  Future<void> _initAgoraEngine() async {
    final granted = await AgoraRtcService.requestPermissions();
    if (!granted) {
      if (mounted) setState(() => _rtcStatusMessage = 'Camera/mic permissions required.');
      return;
    }
    try {
      await _agoraService.initialize(
        eventHandler: RtcEngineEventHandler(
          onJoinChannelSuccess: (c, _) => mounted ? setState(() { _localUid = c.localUid; _joinedChannelId = c.channelId; }) : null,
          onUserJoined: (_, uid, _) => mounted ? setState(() => _remoteUid = uid) : null,
          onFirstRemoteVideoDecoded: (_, uid, _, _, _) => mounted ? setState(() => _remoteUid = uid) : null,
          onRemoteVideoStateChanged: (_, uid, s, _, _) => (s.index >= 1 && s.index <= 3) && mounted ? setState(() => _remoteUid = uid) : null,
          onUserOffline: (_, uid, _) => mounted && _remoteUid == uid ? setState(() => _remoteUid = null) : null,
          onAudioRoutingChanged: (routing) {
            _agoraService.updateAudioRoute(routing);
            if (mounted) {
              setState(() {
                _audioRoute = _agoraService.currentAudioRoute;
                _isSpeakerphone = _agoraService.isSpeakerphone;
              });
            }
          },
          onError: (err, msg) => mounted ? setState(() => _rtcStatusMessage = '$err: $msg') : null,
        ),
      );
      if (mounted) {
        setState(() {
          _isEngineReady = true;
          _isSpeakerphone = _agoraService.isSpeakerphone;
          _audioRoute = _agoraService.currentAudioRoute;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _rtcStatusMessage = 'Init failed: $e');
    }
  }

  void _startTimer(int seconds) {
    _countdownTimer?.cancel();
    _remainingSeconds = seconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        t.cancel();
        // Time is up for this round!
        // Synchronized transition to Break Screen (Meetaway standard: do not call /next-match manually)
        _lastMetPeer = _currentPeer;
        _leaveActiveChannel();
        if (mounted) {
          context.read<SpeedNetworkingBloc>().add(const TransitionToBreakSpeedNetworkingEvent());
        }
      }
    });
  }

  void _startHeartbeat({int intervalSeconds = 4}) {
    if (_heartbeatTimer != null && _heartbeatTimer!.isActive && _currentHeartbeatInterval == intervalSeconds) {
      return;
    }
    _currentHeartbeatInterval = intervalSeconds;
    _heartbeatTimer?.cancel();
    _dispatchHeartbeat();
    _heartbeatTimer = Timer.periodic(Duration(seconds: intervalSeconds), (_) {
      _dispatchHeartbeat();
    });
  }

  void _dispatchHeartbeat() {
    if (mounted) {
      context.read<SpeedNetworkingBloc>().add(HeartbeatSpeedNetworkingEvent(eventId: widget.eventId));
    }
  }

  Future<void> _joinMatchChannel(SpeedNetworkingMatchEntity match) async {
    final channel = match.channelId.isNotEmpty ? match.channelId : widget.fallbackChannelId;
    if (_joinedChannelId == channel || channel.isEmpty) return;
    await _ensureAgoraInitialized();
    if (!_isEngineReady) return;
    if (_joinedChannelId != null) await _agoraService.leaveChannel();
    try {
      await _agoraService.joinChannel(channelId: channel, token: match.token.isNotEmpty ? match.token : widget.fallbackToken);
      if (mounted) setState(() { _joinedChannelId = channel; _rtcStatusMessage = null; });
    } catch (e) {
      if (mounted) setState(() => _rtcStatusMessage = 'Join failed: $e');
    }
  }

  Future<void> _leaveActiveChannel() async {
    if (_joinedChannelId != null) {
      _joinedChannelId = null;
      if (mounted) setState(() => _remoteUid = null);
      await _agoraService.leaveChannel();
    }
  }

  void _manualNextPeer() {
    _lastMetPeer = _currentPeer;
    _activeMatchKey = null;
    _leaveActiveChannel();
    context.read<SpeedNetworkingBloc>().add(GetNextPeerSpeedNetworkingEvent(eventId: widget.eventId));
  }

  Future<void> _exitCall() async {
    _activeMatchKey = null;
    _countdownTimer?.cancel();
    _heartbeatTimer?.cancel();
    context.read<SpeedNetworkingBloc>().add(LeaveSpeedNetworkingSessionEvent(eventId: widget.eventId));
    await _agoraService.dispose();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _heartbeatTimer?.cancel();
    _agoraService.dispose();
    super.dispose();
  }

  void _toggleMic() => setState(() { _isMicMuted = !_isMicMuted; _agoraService.toggleMuteAudio(_isMicMuted); });
  void _toggleVideo() => setState(() { _isVideoDisabled = !_isVideoDisabled; _agoraService.toggleMuteVideo(_isVideoDisabled); });

  void _selectAudioRoute(AudioRoute route) async {
    await _agoraService.selectAudioRoute(route);
    if (mounted) {
      setState(() {
        _isSpeakerphone = _agoraService.isSpeakerphone;
        _audioRoute = _agoraService.currentAudioRoute;
      });
    }
  }

  void _handleSuccessState(SpeedNetworkingSuccess state) {
    final match = state.match;
    final isCompleted = match.eventStatus == 'completed' || match.roundPhase == 'completed';
    final isBreak = match.roundPhase == 'break';
    final isLobby = match.roundPhase == 'lobby' || match.eventStatus == 'pending' || match.currentRound == 0;

    // 1. Break / Lobby / Completed: No active video call
    if (isCompleted || isBreak || isLobby) {
      if (_currentPeer != null) _lastMetPeer = _currentPeer;
      _leaveActiveChannel();
      _activeMatchKey = null;
      _countdownTimer?.cancel();
      _startHeartbeat(intervalSeconds: 3);
      return;
    }

    // 2. Active Round Phase
    final peer = match.peer;
    final bool isDuplicatePeer = peer != null &&
        _seenPeerIds.contains(peer.id) &&
        (_currentPeer == null || _currentPeer!.id != peer.id);
    final bool shouldEnterLounge = match.isBreakRound ||
        match.hasMetAllPeers ||
        peer == null ||
        isDuplicatePeer;

    if (shouldEnterLounge) {
      _currentPeer = null;
      _activeMatchKey = null;
      _countdownTimer?.cancel();
      _leaveActiveChannel();
      _startHeartbeat(intervalSeconds: 3);
    } else {
      _currentPeer = peer;
      _seenPeerIds.add(peer.id);
      _startHeartbeat(intervalSeconds: 5);

      final key = '${match.eventId}_r${match.currentRound}_p${peer.id}';
      if (_activeMatchKey != key) {
        _activeMatchKey = key;
        final seconds = (match.remainingSeconds != null && match.remainingSeconds! > 0)
            ? match.remainingSeconds!
            : match.roundDurationSeconds;
        _startTimer(seconds);
      }
      _joinMatchChannel(match);
    }
  }

  Widget _buildViewport(SpeedNetworkingSuccess state) {
    final match = state.match;
    final isCompleted = match.eventStatus == 'completed' || match.roundPhase == 'completed';
    final isBreak = match.roundPhase == 'break';
    final isLobby = match.roundPhase == 'lobby' || match.eventStatus == 'pending' || match.currentRound == 0;

    // A. Transition Break View (Meetaway standard between rounds)
    if (isBreak) {
      return SpeedNetworkingBreakView(
        match: match,
        lastPeer: _lastMetPeer ?? _currentPeer ?? match.peer,
        onBreakFinished: _manualNextPeer,
        onExit: _exitCall,
      );
    }

    // B. Standby Lounge / Lobby / Completed / All-Peers-Met
    final peer = match.peer;
    final bool isDuplicatePeer = peer != null &&
        _seenPeerIds.contains(peer.id) &&
        (_currentPeer == null || _currentPeer!.id != peer.id);
    final bool showLounge = isCompleted ||
        isLobby ||
        match.isBreakRound ||
        match.hasMetAllPeers ||
        peer == null ||
        isDuplicatePeer;

    if (showLounge) {
      final loungeMatch = (match.hasMetAllPeers || isDuplicatePeer)
          ? SpeedNetworkingMatchEntity(
              eventId: match.eventId,
              eventTitle: match.eventTitle,
              roundDurationSeconds: match.roundDurationSeconds,
              currentRound: match.currentRound,
              totalRounds: match.totalRounds,
              channelId: match.channelId,
              token: match.token,
              agoraAppId: match.agoraAppId,
              isBreakRound: true,
              hasMetAllPeers: true,
              message: match.message,
              peer: null,
              eventStatus: match.eventStatus,
              roundPhase: match.roundPhase,
              activeAttendeesCount: match.activeAttendeesCount,
              breakDurationSeconds: match.breakDurationSeconds,
            )
          : match;
      return SpeedNetworkingLoungeView(
        match: loungeMatch,
        isChecking: state.isSwitchingPeer,
        onCheckNow: () {
          _dispatchHeartbeat();
          context.read<SpeedNetworkingBloc>().add(
            GetNextPeerSpeedNetworkingEvent(eventId: widget.eventId),
          );
        },
        onExit: _exitCall,
      );
    }
    final ch = _joinedChannelId ?? (state.match.channelId.isNotEmpty ? state.match.channelId : widget.fallbackChannelId);
    return SpeedNetworkingActiveViewport(
      engine: _agoraService.engine,
      remoteUid: _remoteUid,
      localUid: _localUid,
      isEngineReady: _isEngineReady,
      isMicMuted: _isMicMuted,
      isVideoDisabled: _isVideoDisabled,
      isSpeakerphone: _isSpeakerphone,
      audioRoute: _audioRoute,
      isSwitching: state.isSwitchingPeer,
      channelId: ch,
      statusMessage: _rtcStatusMessage,
      remainingSeconds: _remainingSeconds,
      match: state.match,
      onToggleMic: _toggleMic,
      onToggleVideo: _toggleVideo,
      onSelectAudioRoute: _selectAudioRoute,
      onFlipCamera: () => _agoraService.switchCamera(),
      onNextPeer: _manualNextPeer,
      onEndCall: _exitCall,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) { if (!didPop) _exitCall(); },
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColor.darkBgGradient,
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocConsumer<SpeedNetworkingBloc, SpeedNetworkingState>(
              listener: (context, state) { if (state is SpeedNetworkingSuccess) _handleSuccessState(state); },
              builder: (context, state) {
                if (state is SpeedNetworkingLoading) return Center(child: Text(state.message, style: const TextStyle(color: Colors.white, fontSize: 14)));
                if (state is SpeedNetworkingError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColor.error.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.error_outline_rounded, color: AppColor.error, size: 32),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context.read<SpeedNetworkingBloc>().add(
                                  JoinSpeedNetworkingEvent(eventId: widget.eventId),
                                );
                              },
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Retry Connection'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _exitCall,
                            child: const Text('Exit Session', style: TextStyle(color: Colors.white70)),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state is SpeedNetworkingSuccess) return _buildViewport(state);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }
}
