import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/peer_profile_entity.dart';

class SpeedNetworkingRemoteVideoView extends StatelessWidget {
  final int? remoteUid;
  final bool isRemoteVideoMuted;
  final String channelId;
  final PeerProfileEntity? peer;
  final AgoraRtcService agoraService;

  const SpeedNetworkingRemoteVideoView({
    super.key,
    required this.remoteUid,
    this.isRemoteVideoMuted = false,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCameraOff
                        ? const Color(0xFF64748B).withValues(alpha: 0.12)
                        : AppColor.primaryBlue.withValues(alpha: 0.12),
                    border: Border.all(
                      color: isCameraOff
                          ? const Color(0xFF64748B).withValues(alpha: 0.3)
                          : AppColor.primaryBlue.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                ),
                AppAvatar(
                  imageUrl: peer?.avatarUrl,
                  name: peer?.name ?? 'Peer',
                  size: 92,
                ),
                if (isCameraOff)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.videocam_off_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              peer?.name ?? 'Connecting...',
              style: const TextStyle(
                color: AppColor.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 6),
            if (peer?.designation != null && peer!.designation.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  '${peer!.designation}${peer!.company.isNotEmpty ? ' • ${peer!.company}' : ''}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColor.white.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
                    size: 14,
                    color: isCameraOff
                        ? const Color(0xFF94A3B8)
                        : AppColor.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isCameraOff
                        ? 'Camera is turned off'
                        : 'Connecting with peer...',
                    style: TextStyle(
                      fontSize: 12,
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
  }
}
