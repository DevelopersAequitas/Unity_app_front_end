import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingCallControls extends StatelessWidget {
  final bool isMicMuted;
  final bool isVideoDisabled;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleVideo;
  final VoidCallback onSwitchCamera;
  final VoidCallback onNextPeer;

  const SpeedNetworkingCallControls({
    super.key,
    required this.isMicMuted,
    required this.isVideoDisabled,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onSwitchCamera,
    required this.onNextPeer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCircleButton(
            icon: isMicMuted ? Icons.mic_off_outlined : Icons.mic_none_outlined,
            isActive: !isMicMuted,
            onPressed: onToggleMic,
          ),
          const SizedBox(width: 12),
          _buildCircleButton(
            icon: isVideoDisabled
                ? Icons.videocam_off_outlined
                : Icons.videocam_outlined,
            isActive: !isVideoDisabled,
            onPressed: onToggleVideo,
          ),
          const SizedBox(width: 12),
          _buildCircleButton(
            icon: Icons.cameraswitch_outlined,
            isActive: true,
            onPressed: onSwitchCamera,
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: onNextPeer,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryBlue,
              foregroundColor: AppColor.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: const Icon(Icons.skip_next_rounded, size: 20),
            label: const Text(
              'Next Peer',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? AppColor.white.withValues(alpha: 0.2)
            : AppColor.error.withValues(alpha: 0.8),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 22, color: AppColor.white),
        onPressed: onPressed,
      ),
    );
  }
}
