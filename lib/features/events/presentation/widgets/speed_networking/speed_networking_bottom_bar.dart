import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingBottomBar extends StatelessWidget {
  final bool isMicMuted, isVideoDisabled, isSwitching;
  final VoidCallback onToggleMic, onToggleVideo, onFlipCamera, onNextPeer;
  final VoidCallback? onEndCall;

  const SpeedNetworkingBottomBar({
    super.key,
    required this.isMicMuted,
    required this.isVideoDisabled,
    required this.isSwitching,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onFlipCamera,
    required this.onNextPeer,
    this.onEndCall,
  });

  Widget _buildCircleButton({required IconData icon, required bool isAlert, required VoidCallback onTap, Color? customBg}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: customBg ?? (isAlert ? AppColor.error : Colors.white.withValues(alpha: 0.14)),
          shape: BoxShape.circle,
          border: Border.all(color: isAlert ? AppColor.error : Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildCircleButton(icon: isMicMuted ? Icons.mic_off_rounded : Icons.mic_rounded, isAlert: isMicMuted, onTap: onToggleMic),
          const SizedBox(width: 10),
          _buildCircleButton(icon: isVideoDisabled ? Icons.videocam_off_rounded : Icons.videocam_rounded, isAlert: isVideoDisabled, onTap: onToggleVideo),
          const SizedBox(width: 10),
          _buildCircleButton(icon: Icons.flip_camera_ios_rounded, isAlert: false, onTap: onFlipCamera),
          const SizedBox(width: 10),
          InkWell(
            onTap: isSwitching ? null : onNextPeer,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: isSwitching ? null : AppColor.brandGradient,
                color: isSwitching ? Colors.white.withValues(alpha: 0.1) : null,
                borderRadius: BorderRadius.circular(22),
                boxShadow: isSwitching ? null : [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.skip_next_rounded, size: 20, color: isSwitching ? Colors.white54 : Colors.white),
                  const SizedBox(width: 4),
                  Text(isSwitching ? '...' : 'Next', style: TextStyle(color: isSwitching ? Colors.white54 : Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
          if (onEndCall != null) ...[
            const SizedBox(width: 10),
            _buildCircleButton(icon: Icons.call_end_rounded, isAlert: true, customBg: AppColor.error, onTap: onEndCall!),
          ],
        ],
      ),
    );
  }
}
