import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import 'speed_networking_audio_route_sheet.dart';

class SpeedNetworkingBottomBar extends StatelessWidget {
  final bool isMicMuted, isVideoDisabled, isSwitching;
  final bool isSpeakerphone;
  final AudioRoute audioRoute;
  final VoidCallback onToggleMic, onToggleVideo;
  final ValueChanged<AudioRoute> onSelectAudioRoute;
  final VoidCallback onFlipCamera, onNextPeer;
  final VoidCallback? onEndCall;

  const SpeedNetworkingBottomBar({
    super.key,
    required this.isMicMuted,
    required this.isVideoDisabled,
    required this.isSpeakerphone,
    required this.audioRoute,
    required this.isSwitching,
    required this.onToggleMic,
    required this.onToggleVideo,
    required this.onSelectAudioRoute,
    required this.onFlipCamera,
    required this.onNextPeer,
    this.onEndCall,
  });

  IconData _getAudioRouteIcon() {
    switch (audioRoute) {
      case AudioRoute.routeBluetoothDeviceHfp:
        return Icons.bluetooth_audio_rounded;
      case AudioRoute.routeHeadset:
      case AudioRoute.routeHeadsetnomic:
        return Icons.headphones_rounded;
      case AudioRoute.routeEarpiece:
        return Icons.phone_in_talk_rounded;
      case AudioRoute.routeSpeakerphone:
      case AudioRoute.routeLoudspeaker:
      default:
        return isSpeakerphone ? Icons.volume_up_rounded : Icons.phone_in_talk_rounded;
    }
  }

  String _getAudioRouteLabel() {
    switch (audioRoute) {
      case AudioRoute.routeBluetoothDeviceHfp:
        return 'Bluetooth Audio';
      case AudioRoute.routeHeadset:
      case AudioRoute.routeHeadsetnomic:
        return 'Headset';
      case AudioRoute.routeEarpiece:
        return 'Earpiece';
      case AudioRoute.routeSpeakerphone:
      case AudioRoute.routeLoudspeaker:
      default:
        return isSpeakerphone ? 'Speakerphone' : 'Earpiece';
    }
  }

  Widget _buildCircleButton({
    required IconData icon,
    required bool isAlert,
    required VoidCallback onTap,
    Color? customBg,
    String? tooltip,
  }) {
    final button = InkWell(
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

    if (tooltip != null) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCircleButton(
              icon: isMicMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
              isAlert: isMicMuted,
              tooltip: isMicMuted ? 'Unmute Mic' : 'Mute Mic',
              onTap: onToggleMic,
            ),
            const SizedBox(width: 8),
            _buildCircleButton(
              icon: isVideoDisabled ? Icons.videocam_off_rounded : Icons.videocam_rounded,
              isAlert: isVideoDisabled,
              tooltip: isVideoDisabled ? 'Turn Camera On' : 'Turn Camera Off',
              onTap: onToggleVideo,
            ),
            const SizedBox(width: 8),
            _buildCircleButton(
              icon: _getAudioRouteIcon(),
              isAlert: false,
              customBg: !isSpeakerphone ? AppColor.primaryPink.withValues(alpha: 0.35) : null,
              tooltip: _getAudioRouteLabel(),
              onTap: () => SpeedNetworkingAudioRouteSheet.show(
                context: context,
                currentRoute: audioRoute,
                isSpeakerphone: isSpeakerphone,
                onSelect: onSelectAudioRoute,
              ),
            ),
            const SizedBox(width: 8),
            _buildCircleButton(
              icon: Icons.flip_camera_ios_rounded,
              isAlert: false,
              tooltip: 'Flip Camera',
              onTap: onFlipCamera,
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: isSwitching ? null : onNextPeer,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  gradient: isSwitching ? null : AppColor.brandGradient,
                  color: isSwitching ? Colors.white.withValues(alpha: 0.1) : null,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: isSwitching
                      ? null
                      : [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.skip_next_rounded, size: 20, color: isSwitching ? Colors.white54 : Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      isSwitching ? '...' : 'Next',
                      style: TextStyle(
                        color: isSwitching ? Colors.white54 : Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onEndCall != null) ...[
              const SizedBox(width: 8),
              _buildCircleButton(
                icon: Icons.call_end_rounded,
                isAlert: true,
                customBg: AppColor.error,
                tooltip: 'Leave Networking',
                onTap: onEndCall!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
