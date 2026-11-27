import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingCallControls extends StatelessWidget {
  final bool isMicMuted;
  final bool isVideoDisabled;
  final bool isNextPeerLoading;
  final int secondsRemaining;
  final bool showExtendButton;
  final bool canExtend;
  final int extendCooldownSeconds;
  final bool isExtending;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleVideo;
  final VoidCallback onSwitchCamera;
  final VoidCallback onNextPeer;
  final VoidCallback? onExtend;

  const SpeedNetworkingCallControls({
    super.key,
    required this.isMicMuted,
    required this.isVideoDisabled,
    this.isNextPeerLoading = false,
    this.secondsRemaining = 60,
    this.showExtendButton = false,
    this.canExtend = false,
    this.extendCooldownSeconds = 0,
    this.isExtending = false,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onSwitchCamera,
    required this.onNextPeer,
    this.onExtend,
  });

  @override
  Widget build(BuildContext context) {
    final shouldShowExtend = showExtendButton && secondsRemaining > 0;
    final isExtendEnabled = shouldShowExtend &&
        canExtend &&
        extendCooldownSeconds <= 0 &&
        !isExtending &&
        onExtend != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          _buildCircleButton(
            icon: isMicMuted ? Icons.mic_off_outlined : Icons.mic_none_outlined,
            isActive: !isMicMuted,
            onPressed: onToggleMic,
          ),
          _buildCircleButton(
            icon: isVideoDisabled
                ? Icons.videocam_off_outlined
                : Icons.videocam_outlined,
            isActive: !isVideoDisabled,
            onPressed: onToggleVideo,
          ),
          _buildCircleButton(
            icon: Icons.cameraswitch_outlined,
            isActive: true,
            onPressed: onSwitchCamera,
          ),
          if (shouldShowExtend)
            _buildExtendButton(isEnabled: isExtendEnabled),
          ElevatedButton.icon(
            onPressed: isNextPeerLoading ? null : onNextPeer,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryBlue,
              foregroundColor: AppColor.white,
              disabledBackgroundColor: AppColor.primaryBlue.withValues(
                alpha: 0.55,
              ),
              disabledForegroundColor: AppColor.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: isNextPeerLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColor.white,
                    ),
                  )
                : const Icon(Icons.skip_next_rounded, size: 20),
            label: Text(
              isNextPeerLoading ? 'Advancing...' : 'Next Peer',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtendButton({required bool isEnabled}) {
    final label = extendCooldownSeconds > 0
        ? 'Extend (${extendCooldownSeconds}s)'
        : (isExtending ? 'Extending...' : 'Extend +1 Min');

    return OutlinedButton.icon(
      key: const ValueKey('speed_call_extend_button'),
      onPressed: isEnabled ? onExtend : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColor.white,
        disabledForegroundColor: AppColor.white.withValues(alpha: 0.55),
        backgroundColor: isEnabled
            ? AppColor.white.withValues(alpha: 0.14)
            : AppColor.white.withValues(alpha: 0.06),
        side: BorderSide(
          color: isEnabled
              ? AppColor.white.withValues(alpha: 0.45)
              : AppColor.white.withValues(alpha: 0.18),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      icon: isExtending
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColor.white,
              ),
            )
          : const Icon(Icons.more_time_rounded, size: 17),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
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
