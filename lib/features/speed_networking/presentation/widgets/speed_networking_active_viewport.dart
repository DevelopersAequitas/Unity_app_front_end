import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../services/speed_networking_pip_service.dart';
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
  final VoidCallback? onPip;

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
    this.onPip,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: SpeedNetworkingPipService.instance.isInPipNotifier,
      builder: (context, isInPip, _) {
        if (isInPip) {
          // In Picture-in-Picture mode, render clean video feed without distracting controls
          return Stack(
            fit: StackFit.expand,
            children: [
              SpeedNetworkingRemoteVideoView(
                remoteUid: state.remoteUid,
                isRemoteVideoMuted: state.isRemoteVideoMuted,
                isRemoteAudioMuted: state.isRemoteAudioMuted,
                channelId: state.match.channelId,
                peer: state.match.peer,
                agoraService: agoraService,
              ),
              if (state.isRemoteAudioMuted && state.remoteUid != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mic_off_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          );
        }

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
            isRemoteAudioMuted: state.isRemoteAudioMuted,
            channelId: state.match.channelId,
            peer: state.match.peer,
            agoraService: agoraService,
          ),
        ),
        if (state.isRemoteAudioMuted && state.remoteUid != null)
          Positioned(
            top: 68,
            left: 16,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.mic_off_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'is muted',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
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
              onPip: onPip,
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
                      SpeedNetworkingPeerInfoSheet(
                        peer: state.match.peer,
                        isRemoteAudioMuted: state.isRemoteAudioMuted,
                      ),
                      SizedBox(height: gap),
                      SpeedNetworkingCallControls(
                        isMicMuted: state.isMicMuted,
                        isVideoDisabled: state.isVideoDisabled,
                        isNextPeerLoading: state.isLeavingOrAdvancing,
                        secondsRemaining: state.secondsRemaining,
                        showExtendButton:
                            state.secondsRemaining <= 60 &&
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
      },
    );
  }
}
