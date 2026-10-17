import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/agora_constants.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../widgets/speed_networking/speed_networking_bottom_bar.dart';
import '../widgets/speed_networking/speed_networking_expired_dialog.dart';
import '../widgets/speed_networking/speed_networking_pip_view.dart';
import '../widgets/speed_networking/speed_networking_top_bar.dart';
import '../widgets/speed_networking/speed_networking_remote_view.dart';

class SpeedNetworkingCallScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;
  final String initialChannelId;
  final String? token;
  final int roundDurationSeconds;

  const SpeedNetworkingCallScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
    required this.initialChannelId,
    this.token,
    this.roundDurationSeconds = AgoraConstants.defaultRoundDurationSeconds,
  });

  @override
  State<SpeedNetworkingCallScreen> createState() => _SpeedNetworkingCallScreenState();
}

class _SpeedNetworkingCallScreenState extends State<SpeedNetworkingCallScreen> {
  final AgoraRtcService _agoraService = AgoraRtcService();
  late String _currentChannelId;
  int _currentRound = 1;
  int? _remoteUid;
  bool _isEngineReady = false, _isMicMuted = false, _isVideoDisabled = false, _isSwitchingPeer = false;
  String? _statusMessage;
  late int _remainingSeconds;
  Timer? _countdownTimer;
  Offset _localPipPosition = const Offset(16, 76);

  @override
  void initState() {
    super.initState();
    _currentChannelId = widget.initialChannelId;
    _startRoundTimer();
    _initCall();
  }

  void _startRoundTimer() {
    _countdownTimer?.cancel();
    _remainingSeconds = widget.roundDurationSeconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        t.cancel();
        _onTimeExpired();
      }
    });
  }

  Future<void> _initCall() async {
    final granted = await AgoraRtcService.requestPermissions();
    if (!granted) return;
    try {
      await _agoraService.initialize(
        eventHandler: RtcEngineEventHandler(
          onJoinChannelSuccess: (conn, elapsed) => setState(() { _isSwitchingPeer = false; _statusMessage = null; }),
          onUserJoined: (conn, uid, elapsed) => setState(() => _remoteUid = uid),
          onUserOffline: (conn, uid, reason) => setState(() { if (_remoteUid == uid) _remoteUid = null; }),
          onError: (err, msg) => debugPrint('Agora error code: $err, message: $msg'),
        ),
      );
      if (mounted) setState(() => _isEngineReady = true);
      await _agoraService.joinChannel(channelId: _currentChannelId, token: widget.token);
    } catch (e) {
      debugPrint('RTC Init error: $e');
    }
  }

  void _onTimeExpired() {
    SpeedNetworkingExpiredDialog.show(
      context: context,
      onExit: _leaveAndExit,
      onNextPeer: _switchToNextPeer,
    );
  }

  Future<void> _switchToNextPeer() async {
    setState(() {
      _isSwitchingPeer = true;
      _remoteUid = null;
      _currentRound++;
      _currentChannelId = '${widget.eventId}_pair_r$_currentRound';
    });
    _startRoundTimer();
    try {
      await _agoraService.leaveChannel();
      await _agoraService.joinChannel(channelId: _currentChannelId, token: widget.token);
    } catch (e) {
      debugPrint('Next peer error: $e');
    }
  }

  Future<void> _leaveAndExit() async {
    _countdownTimer?.cancel();
    await _agoraService.dispose();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _agoraService.dispose();
    super.dispose();
  }

  void _toggleMic() {
    setState(() => _isMicMuted = !_isMicMuted);
    _agoraService.toggleMuteAudio(_isMicMuted);
  }

  void _toggleVideo() {
    setState(() => _isVideoDisabled = !_isVideoDisabled);
    _agoraService.toggleMuteVideo(_isVideoDisabled);
  }

  @override
  Widget build(BuildContext context) {
    final engine = _agoraService.engine;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveAndExit();
      },
      child: AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: SpeedNetworkingRemoteView(
                    engine: engine,
                    remoteUid: _remoteUid,
                    isSwitching: _isSwitchingPeer,
                    channelId: _currentChannelId,
                    statusMessage: _statusMessage,
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: SpeedNetworkingTopBar(
                    title: widget.eventTitle,
                    round: _currentRound,
                    remainingSeconds: _remainingSeconds,
                    onExit: _leaveAndExit,
                  ),
                ),
                if (_isEngineReady && engine != null)
                  SpeedNetworkingPipView(
                    engine: engine,
                    isVideoDisabled: _isVideoDisabled,
                    position: _localPipPosition,
                    onPanUpdate: (p) => setState(() => _localPipPosition = p),
                    onFlipCamera: () => _agoraService.switchCamera(),
                  ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: SpeedNetworkingBottomBar(
                    isMicMuted: _isMicMuted,
                    isVideoDisabled: _isVideoDisabled,
                    isSwitching: _isSwitchingPeer,
                    onToggleMic: _toggleMic,
                    onToggleVideo: _toggleVideo,
                    onFlipCamera: () => _agoraService.switchCamera(),
                    onNextPeer: _switchToNextPeer,
                    onEndCall: _leaveAndExit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
