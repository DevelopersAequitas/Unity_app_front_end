import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingRemoteVideoView extends StatelessWidget {
  final int? remoteUid;
  final bool isRemoteVideoMuted;
  final bool isRemoteAudioMuted;
  final String channelId;
  final PeerProfileEntity? peer;
  final AgoraRtcService agoraService;

  const SpeedNetworkingRemoteVideoView({
    super.key,
    required this.remoteUid,
    this.isRemoteVideoMuted = false,
    this.isRemoteAudioMuted = false,
    required this.channelId,
    required this.peer,
    required this.agoraService,
  });

  @override
  Widget build(BuildContext context) {
    final engine = agoraService.engine;

    // Only render Agora video when the remote user is present, camera is active, and engine is ready
    if (remoteUid != null && !isRemoteVideoMuted && engine != null) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: engine,
          canvas: VideoCanvas(uid: remoteUid),
          connection: RtcConnection(channelId: channelId),
          useFlutterTexture: defaultTargetPlatform == TargetPlatform.iOS,
        ),
      );
    }

    final isCameraOff = remoteUid != null && isRemoteVideoMuted;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF0A0F1D),
            Color(0xFF020617),
          ],
        ),
      ),
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMini =
                constraints.maxHeight < 360 || constraints.maxWidth < 220;
            final avatarSize = isMini ? 48.0 : 108.0;
            final ringSize = isMini ? 56.0 : 122.0;
            final nameFontSize = isMini ? 12.0 : 21.0;
            final spacingAfterAvatar = isMini ? 6.0 : 18.0;
            final spacingAfterName = isMini ? 4.0 : 12.0;

            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMini ? 8 : 24,
                  vertical: isMini ? 6 : 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: ringSize,
                          height: ringSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCameraOff
                                ? const Color(0xFF64748B).withValues(alpha: 0.12)
                                : AppColor.primaryBlue.withValues(alpha: 0.12),
                            border: Border.all(
                              color: isCameraOff
                                  ? const Color(0xFF64748B).withValues(alpha: 0.3)
                                  : AppColor.primaryBlue.withValues(alpha: 0.3),
                              width: isMini ? 1.5 : 2,
                            ),
                          ),
                        ),
                        AppAvatar(
                          imageUrl: peer?.avatarUrl,
                          name: peer?.name ?? 'Peer',
                          size: avatarSize,
                        ),
                        if (isCameraOff)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(isMini ? 3 : 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: isMini ? 1.5 : 2,
                                ),
                              ),
                              child: Icon(
                                Icons.videocam_off_rounded,
                                color: Colors.white,
                                size: isMini ? 9 : 14,
                              ),
                            ),
                          ),
                        if (isRemoteAudioMuted)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            child: Container(
                              padding: EdgeInsets.all(isMini ? 3 : 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: isMini ? 1.5 : 2,
                                ),
                              ),
                              child: Icon(
                                Icons.mic_off_rounded,
                                color: Colors.white,
                                size: isMini ? 9 : 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: spacingAfterAvatar),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMini ? 6 : 24,
                      ),
                      child: Text(
                        peer?.name ?? 'Connecting...',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColor.white,
                          fontSize: nameFontSize,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    SizedBox(height: spacingAfterName),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMini ? 8 : 14,
                        vertical: isMini ? 3 : 7,
                      ),
                      decoration: BoxDecoration(
                        color: isCameraOff
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColor.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isCameraOff
                              ? Colors.white.withValues(alpha: 0.15)
                              : AppColor.primaryBlue.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCameraOff
                                ? Icons.videocam_off_rounded
                                : Icons.sync_rounded,
                            size: isMini ? 10 : 14,
                            color: isCameraOff
                                ? const Color(0xFF94A3B8)
                                : AppColor.primaryBlue,
                          ),
                          SizedBox(width: isMini ? 4 : 6),
                          Text(
                            isCameraOff
                                ? 'Camera off'
                                : (isMini
                                    ? 'Connecting...'
                                    : 'Connecting with peer...'),
                            style: TextStyle(
                              fontSize: isMini ? 9 : 12,
                              fontWeight: FontWeight.w500,
                              color: isCameraOff
                                  ? const Color(0xFFCBD5E1)
                                  : AppColor.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
