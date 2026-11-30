import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/agora_rtc_service.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingLocalPipView extends StatelessWidget {
  final bool isVideoDisabled;
  final AgoraRtcService agoraService;
  final double width;
  final double height;
  final double borderRadius;

  const SpeedNetworkingLocalPipView({
    super.key,
    required this.isVideoDisabled,
    required this.agoraService,
    this.width = 104,
    this.height = 148,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final engine = agoraService.engine;
    final isCompact = width < 60;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColor.darkSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColor.white.withValues(alpha: isCompact ? 0.45 : 0.3),
          width: isCompact ? 1.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withValues(alpha: 0.35),
            blurRadius: isCompact ? 4 : 8,
            offset: Offset(0, isCompact ? 2 : 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: isVideoDisabled || engine == null
          ? Container(
              color: const Color(0xFF0F172A),
              child: Center(
                child: isCompact
                    ? const Icon(
                        Icons.videocam_off_rounded,
                        color: Color(0xFF94A3B8),
                        size: 14,
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.videocam_off_rounded,
                            color: Color(0xFF94A3B8),
                            size: 26,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Camera Off',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
              ),
            )
          : AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: engine,
                canvas: const VideoCanvas(uid: 0),
                useFlutterTexture: defaultTargetPlatform == TargetPlatform.iOS,
              ),
            ),
    );
  }
}
