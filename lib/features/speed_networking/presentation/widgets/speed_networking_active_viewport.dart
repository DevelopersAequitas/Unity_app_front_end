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
  final VoidCallback? onExtend;

  const SpeedNetworkingActiveViewport({
    super.key,
    required this.state,
    required this.agoraService,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onSwitchCamera,
    required this.onNextPeer,
    required this.onLeave,
    this.onExtend,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCompact = screenHeight < 680;
    final gap = isCompact ? 8.0 : 12.0;
    final bottomPad = isCompact ? 8.0 : 16.0;

    return Stack(
      children: [
        Positioned.fill(
          child: SpeedNetworkingRemoteVideoView(
            remoteUid: state.remoteUid,
            isRemoteVideoMuted: state.isRemoteVideoMuted,
            channelId: state.match.channelId,
            peer: state.match.peer,
            agoraService: agoraService,
          ),
        ),
        Positioned(
          top: 68,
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
              currentRound: state.currentRound,
              totalRounds: state.match.totalRounds,
              secondsRemaining: state.secondsRemaining,
              onLeave: onLeave,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomPad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SpeedNetworkingPeerInfoSheet(peer: state.match.peer),
                      SizedBox(height: gap),
                      SpeedNetworkingCallControls(
                        isMicMuted: state.isMicMuted,
                        isVideoDisabled: state.isVideoDisabled,
                        isNextPeerLoading: state.isLeavingOrAdvancing,
                        secondsRemaining: state.secondsRemaining,
                        showExtendButton:
                            state.secondsRemaining <= 30 &&
                            state.secondsRemaining > 0,
                        canExtend: state.canExtend,
                        extendCooldownSeconds: state.extendCooldownSeconds,
                        isExtending: state.isExtending,
                        onToggleMic: onToggleMic,
                        onToggleVideo: onToggleVideo,
                        onSwitchCamera: onSwitchCamera,
                        onNextPeer: onNextPeer,
                        onExtend: onExtend,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
