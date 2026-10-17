import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingPipView extends StatelessWidget {
  final RtcEngine engine;
  final bool isVideoDisabled;
  final Offset position;
  final ValueChanged<Offset> onPanUpdate;
  final VoidCallback? onFlipCamera;

  const SpeedNetworkingPipView({
    super.key,
    required this.engine,
    required this.isVideoDisabled,
    required this.position,
    required this.onPanUpdate,
    this.onFlipCamera,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Positioned(
      top: position.dy,
      right: position.dx,
      child: GestureDetector(
        onPanUpdate: (details) {
          final size = MediaQuery.of(context).size;
          final newX = (position.dx - details.delta.dx).clamp(16.0, size.width - 128);
          final newY = (position.dy + details.delta.dy).clamp(64.0, size.height - 240);
          onPanUpdate(Offset(newX, newY));
        },
        child: Container(
          width: 108,
          height: 152,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isVideoDisabled)
                  Center(
                    child: Icon(
                      Icons.videocam_off_outlined,
                      color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                      size: 24,
                    ),
                  )
                else
                  AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: engine,
                      canvas: const VideoCanvas(uid: 0),
                    ),
                  ),
                Positioned(
                  bottom: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      gradient: AppColor.brandGradient,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'You',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                if (onFlipCamera != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onFlipCamera,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white, size: 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
