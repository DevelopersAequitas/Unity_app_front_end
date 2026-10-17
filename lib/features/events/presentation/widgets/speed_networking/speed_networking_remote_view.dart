import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'speed_networking_waiting_view.dart';

class SpeedNetworkingRemoteView extends StatelessWidget {
  final RtcEngine? engine;
  final int? remoteUid;
  final bool isSwitching;
  final String channelId;
  final String? statusMessage;

  const SpeedNetworkingRemoteView({
    super.key,
    required this.engine,
    required this.remoteUid,
    required this.isSwitching,
    required this.channelId,
    this.statusMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (remoteUid != null && engine != null && !isSwitching) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: engine!,
          canvas: VideoCanvas(uid: remoteUid!),
          connection: RtcConnection(channelId: channelId),
        ),
      );
    }
    return SpeedNetworkingWaitingView(
      isSwitching: isSwitching,
      channelId: channelId,
      statusMessage: statusMessage,
    );
  }
}
