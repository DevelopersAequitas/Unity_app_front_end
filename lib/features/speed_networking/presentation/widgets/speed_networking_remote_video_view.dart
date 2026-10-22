import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingRemoteVideoView extends StatelessWidget {
  final int? remoteUid;
  final String channelId;
  final PeerProfileEntity? peer;
  final AgoraRtcService agoraService;

  const SpeedNetworkingRemoteVideoView({
    super.key,
    required this.remoteUid,
    required this.channelId,
    required this.peer,
    required this.agoraService,
  });

  @override
  Widget build(BuildContext context) {
    final engine = agoraService.engine;

    if (remoteUid != null && engine != null) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: engine,
          canvas: VideoCanvas(uid: remoteUid),
          connection: RtcConnection(channelId: channelId),
        ),
      );
    }

    return Container(
      color: AppColor.darkBackground,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAvatar(
              imageUrl: peer?.avatarUrl,
              name: peer?.name ?? 'Peer',
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              peer?.name ?? 'Connecting...',
              style: const TextStyle(
                color: AppColor.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              peer?.designation ?? 'Waiting for peer video stream...',
              style: TextStyle(
                color: AppColor.white.withValues(alpha: 0.7),
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
