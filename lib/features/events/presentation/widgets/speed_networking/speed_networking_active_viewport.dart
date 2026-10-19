import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../domain/entities/speed_networking_match_entity.dart';
import 'speed_networking_bottom_bar.dart';
import 'speed_networking_local_half_view.dart';
import 'speed_networking_peer_half_view.dart';
import 'speed_networking_top_bar.dart';

class SpeedNetworkingActiveViewport extends StatelessWidget {
  final RtcEngine? engine;
  final int? remoteUid;
  final int? localUid;
  final bool isEngineReady;
  final bool isMicMuted;
  final bool isVideoDisabled;
  final bool isSpeakerphone;
  final AudioRoute audioRoute;
  final bool isSwitching;
  final String channelId;
  final String? statusMessage;
  final int remainingSeconds;
  final SpeedNetworkingMatchEntity match;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleVideo;
  final ValueChanged<AudioRoute> onSelectAudioRoute;
  final VoidCallback onFlipCamera;
  final VoidCallback onNextPeer;
  final VoidCallback onEndCall;

  const SpeedNetworkingActiveViewport({
    super.key,
    required this.engine,
    required this.remoteUid,
    this.localUid,
    required this.isEngineReady,
    required this.isMicMuted,
    required this.isVideoDisabled,
    required this.isSpeakerphone,
    required this.audioRoute,
    required this.isSwitching,
    required this.channelId,
    this.statusMessage,
    required this.remainingSeconds,
    required this.match,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onSelectAudioRoute,
    required this.onFlipCamera,
    required this.onNextPeer,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Column(
            children: [
              Expanded(
                child: SpeedNetworkingPeerHalfView(
                  engine: engine,
                  remoteUid: remoteUid,
                  localUid: localUid,
                  isSwitching: isSwitching,
                  channelId: channelId,
                  match: match,
                ),
              ),
              Expanded(
                child: SpeedNetworkingLocalHalfView(
                  engine: engine,
                  localUid: localUid,
                  isEngineReady: isEngineReady,
                  isVideoDisabled: isVideoDisabled,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 8,
          left: 12,
          right: 12,
          child: SpeedNetworkingTopBar(
            title: match.eventTitle,
            round: match.currentRound,
            remainingSeconds: remainingSeconds,
            peerName: match.peer?.name,
            onExit: onEndCall,
          ),
        ),
        Positioned(
          bottom: 14,
          left: 16,
          right: 16,
          child: Center(
            child: SpeedNetworkingBottomBar(
              isMicMuted: isMicMuted,
              isVideoDisabled: isVideoDisabled,
              isSpeakerphone: isSpeakerphone,
              audioRoute: audioRoute,
              isSwitching: isSwitching,
              onToggleMic: onToggleMic,
              onToggleVideo: onToggleVideo,
              onSelectAudioRoute: onSelectAudioRoute,
              onFlipCamera: onFlipCamera,
              onNextPeer: onNextPeer,
              onEndCall: onEndCall,
            ),
          ),
        ),
      ],
    );
  }
}
