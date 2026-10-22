import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingLocalPipView extends StatelessWidget {
  final bool isVideoDisabled;
  final AgoraRtcService agoraService;

  const SpeedNetworkingLocalPipView({
    super.key,
    required this.isVideoDisabled,
    required this.agoraService,
  });

  @override
  Widget build(BuildContext context) {
    final engine = agoraService.engine;

    return Container(
      width: 104,
      height: 148,
      decoration: BoxDecoration(
        color: AppColor.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.white.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: isVideoDisabled || engine == null
          ? const Center(
              child: Icon(
                Icons.videocam_off_outlined,
                color: AppColor.white,
                size: 28,
              ),
            )
          : AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: engine,
                canvas: const VideoCanvas(uid: 0),
              ),
            ),
    );
  }
}
