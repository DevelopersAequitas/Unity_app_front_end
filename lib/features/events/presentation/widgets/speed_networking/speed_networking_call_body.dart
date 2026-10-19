import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/services/agora_rtc_service.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/widgets/app_gradient_background.dart';
import 'package:unity_app/features/events/data/datasources/speed_networking_remote_datasource.dart';
import 'package:unity_app/features/events/domain/entities/speed_networking_match_entity.dart';
import 'package:unity_app/features/events/presentation/bloc/speed_networking_bloc.dart';
import 'package:unity_app/features/events/presentation/bloc/speed_networking_event.dart';
import 'package:unity_app/features/events/presentation/bloc/speed_networking_state.dart';
import 'speed_networking_active_viewport.dart';
import 'speed_networking_expired_dialog.dart';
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
  final SpeedNetworkingRemoteDataSource _remoteDataSource = SpeedNetworkingRemoteDataSourceImpl();
  String? _joinedChannelId, _rtcStatusMessage, _activeMatchKey;
  int? _localUid, _remoteUid;
  bool _isEngineReady = false, _isMicMuted = false, _isVideoDisabled = false;
  bool _isSpeakerphone = true;
  AudioRoute _audioRoute = AudioRoute.routeSpeakerphone;
  SpeedNetworkingPeerEntity? _currentPeer;
  final Set<String> _seenPeerIds = <String>{};
  late int _remainingSeconds;
  Timer? _countdownTimer, _loungePollTimer, _heartbeatTimer;
  Future<void>? _initFuture;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.fallbackDuration;
    _ensureAgoraInitialized();
    _startHeartbeat();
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
        SpeedNetworkingExpiredDialog.show(
          context: context,
          peer: _currentPeer,
          onExit: _exitCall,
          onNextPeer: _requestNextPeer,
        );
      }
    });
  }

  void _startLoungePolling() {
    _loungePollTimer?.cancel();
    if (mounted) context.read<SpeedNetworkingBloc>().add(PollSpeedNetworkingMatchEvent(eventId: widget.eventId));
    _loungePollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) context.read<SpeedNetworkingBloc>().add(PollSpeedNetworkingMatchEvent(eventId: widget.eventId));
    });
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

  void _requestNextPeer() {
    _activeMatchKey = null; _leaveActiveChannel();
    context.read<SpeedNetworkingBloc>().add(GetNextPeerSpeedNetworkingEvent(eventId: widget.eventId));
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _remoteDataSource.sendHeartbeat(eventId: widget.eventId);
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        _remoteDataSource.sendHeartbeat(eventId: widget.eventId);
      }
    });
  }

  Future<void> _exitCall() async {
    _activeMatchKey = null;
    _countdownTimer?.cancel();
    _loungePollTimer?.cancel();
    _heartbeatTimer?.cancel();
    context.read<SpeedNetworkingBloc>().add(LeaveSpeedNetworkingSessionEvent(eventId: widget.eventId));
    await _agoraService.dispose();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _loungePollTimer?.cancel();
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
    final peer = state.match.peer;
    final bool isDuplicatePeer = peer != null &&
        _seenPeerIds.contains(peer.id) &&
        (_currentPeer == null || _currentPeer!.id != peer.id);
    final bool shouldEnterLounge = state.match.isBreakRound ||
        state.match.hasMetAllPeers ||
        peer == null ||
        isDuplicatePeer;

    if (shouldEnterLounge) {
      _currentPeer = null;
      _activeMatchKey = null;
      _countdownTimer?.cancel();
      _leaveActiveChannel();
      _startLoungePolling();
    } else {
      _currentPeer = peer;
      _seenPeerIds.add(peer.id);
      _loungePollTimer?.cancel();
      final key = '${state.match.eventId}_r${state.match.currentRound}_p${peer.id}';
      if (_activeMatchKey != key) {
        _activeMatchKey = key;
        final seconds = (state.match.remainingSeconds != null && state.match.remainingSeconds! > 0)
            ? state.match.remainingSeconds!
            : state.match.roundDurationSeconds;
        _startTimer(seconds);
      }
      _joinMatchChannel(state.match);
    }
  }

  Widget _buildViewport(SpeedNetworkingSuccess state) {
    final peer = state.match.peer;
    final bool isDuplicatePeer = peer != null &&
        _seenPeerIds.contains(peer.id) &&
        (_currentPeer == null || _currentPeer!.id != peer.id);
    final bool showLounge = state.match.isBreakRound ||
        state.match.hasMetAllPeers ||
        peer == null ||
        isDuplicatePeer;

    if (showLounge) {
      final loungeMatch = (state.match.hasMetAllPeers || isDuplicatePeer)
          ? SpeedNetworkingMatchEntity(
              eventId: state.match.eventId,
              eventTitle: state.match.eventTitle,
              roundDurationSeconds: state.match.roundDurationSeconds,
              currentRound: state.match.currentRound,
              totalRounds: state.match.totalRounds,
              channelId: state.match.channelId,
              token: state.match.token,
              agoraAppId: state.match.agoraAppId,
              isBreakRound: true,
              hasMetAllPeers: true,
              message: state.match.message,
              peer: null,
            )
          : state.match;
      return SpeedNetworkingLoungeView(
        match: loungeMatch,
        isChecking: state.isSwitchingPeer,
        onCheckNow: _requestNextPeer,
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
      onNextPeer: _requestNextPeer,
      onEndCall: _exitCall,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) { if (!didPop) _exitCall(); },
      child: AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocConsumer<SpeedNetworkingBloc, SpeedNetworkingState>(
              listener: (context, state) { if (state is SpeedNetworkingSuccess) _handleSuccessState(state); },
              builder: (context, state) {
                if (state is SpeedNetworkingLoading) return Center(child: Text(state.message, style: const TextStyle(color: Colors.white, fontSize: 14)));
                if (state is SpeedNetworkingError) return Center(child: Text(state.message, style: const TextStyle(color: AppColor.error, fontSize: 14)));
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
