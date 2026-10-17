import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'speed_networking_waiting_view.dart';

class SpeedNetworkingRemoteView extends StatelessWidget {
  final RtcEngine? engine;
  final int? remoteUid;
  final int? localUid;
  final bool isSwitching;
  final String channelId;
  final String? statusMessage;

  const SpeedNetworkingRemoteView({
    super.key,
    required this.engine,
    required this.remoteUid,
    this.localUid,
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
          connection: RtcConnection(channelId: channelId, localUid: localUid),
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
