import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingBottomBar extends StatelessWidget {
  final bool isMicMuted;
  final bool isVideoDisabled;
  final bool isSwitching;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleVideo;
  final VoidCallback onFlipCamera;
  final VoidCallback onNextPeer;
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

  Widget _buildCircleButton({
    required IconData icon,
    required bool isActive,
    required bool isDark,
    required VoidCallback onTap,
    Color? activeColor,
  }) {
    final color = activeColor ?? AppColor.primaryPink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.12)
              : (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle),
          shape: BoxShape.circle,
          border: Border.all(
            color: isActive ? color : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 22,
          color: isActive ? color : (isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            gradient: isSwitching ? null : AppColor.brandGradient,
            color: isSwitching ? (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle) : null,
            borderRadius: BorderRadius.circular(24),
            boxShadow: isSwitching
                ? null
                : [
                    BoxShadow(
                      color: AppColor.primaryPink.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            onPressed: isSwitching ? null : onNextPeer,
            icon: const Icon(Icons.skip_next_rounded, size: 22),
            label: Text(
              isSwitching ? 'Connecting Next Peer...' : 'Next Peer',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildCircleButton(
                icon: isMicMuted ? Icons.mic_off_outlined : Icons.mic_outlined,
                isActive: isMicMuted,
                isDark: isDark,
                onTap: onToggleMic,
              ),
              _buildCircleButton(
                icon: isVideoDisabled ? Icons.videocam_off_outlined : Icons.videocam_outlined,
                isActive: isVideoDisabled,
                isDark: isDark,
                onTap: onToggleVideo,
              ),
              _buildCircleButton(
                icon: Icons.flip_camera_ios_outlined,
                isActive: false,
                isDark: isDark,
                onTap: onFlipCamera,
              ),
              if (onEndCall != null)
                _buildCircleButton(
                  icon: Icons.call_end_rounded,
                  isActive: true,
                  isDark: isDark,
                  activeColor: AppColor.error,
                  onTap: onEndCall!,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
