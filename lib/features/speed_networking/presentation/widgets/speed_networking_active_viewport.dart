import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../bloc/speed_networking_state.dart';
import 'speed_networking_call_controls.dart';
import 'speed_networking_call_top_bar.dart';
import 'speed_networking_local_pip_view.dart';
import 'speed_networking_peer_info_sheet.dart';
import 'speed_networking_remote_video_view.dart';

class SpeedNetworkingActiveViewport extends StatelessWidget {
  final SpeedNetworkingInCall state;
  final AgoraRtcService agoraService;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleVideo;
  final VoidCallback onSwitchCamera;
  final VoidCallback onNextPeer;
  final VoidCallback onLeave;

  const SpeedNetworkingActiveViewport({
    super.key,
    required this.state,
    required this.agoraService,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onSwitchCamera,
    required this.onNextPeer,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: SpeedNetworkingRemoteVideoView(
            remoteUid: state.remoteUid,
            channelId: state.match.channelId,
            peer: state.match.peer,
            agoraService: agoraService,
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: SafeArea(
            child: SpeedNetworkingLocalPipView(
              isVideoDisabled: state.isVideoDisabled,
              agoraService: agoraService,
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: SpeedNetworkingCallTopBar(
              currentRound: state.match.currentRound,
              totalRounds: state.match.totalRounds,
              secondsRemaining: state.secondsRemaining,
              onLeave: onLeave,
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          child: SpeedNetworkingPeerInfoSheet(peer: state.match.peer),
        ),
        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Center(
              child: SpeedNetworkingCallControls(
                isMicMuted: state.isMicMuted,
                isVideoDisabled: state.isVideoDisabled,
                onToggleMic: onToggleMic,
                onToggleVideo: onToggleVideo,
                onSwitchCamera: onSwitchCamera,
                onNextPeer: onNextPeer,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
