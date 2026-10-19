import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class AudioOutputOption {
  final AudioRoute route;
  final String title;
  final String subtitle;
  final IconData icon;

  const AudioOutputOption({
    required this.route,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class SpeedNetworkingAudioRouteSheet extends StatelessWidget {
  final AudioRoute currentRoute;
  final bool isSpeakerphone;
  final ValueChanged<AudioRoute> onSelect;

  const SpeedNetworkingAudioRouteSheet({
    super.key,
    required this.currentRoute,
    required this.isSpeakerphone,
    required this.onSelect,
  });

  static Future<void> show({
    required BuildContext context,
    required AudioRoute currentRoute,
    required bool isSpeakerphone,
    required ValueChanged<AudioRoute> onSelect,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SpeedNetworkingAudioRouteSheet(
        currentRoute: currentRoute,
        isSpeakerphone: isSpeakerphone,
        onSelect: onSelect,
      ),
    );
  }

  bool _isOptionSelected(AudioRoute route) {
    if (route == AudioRoute.routeSpeakerphone) {
      return isSpeakerphone ||
          currentRoute == AudioRoute.routeSpeakerphone ||
          currentRoute == AudioRoute.routeLoudspeaker;
    }
    if (route == AudioRoute.routeEarpiece) {
      return !isSpeakerphone &&
          (currentRoute == AudioRoute.routeEarpiece ||
              currentRoute == AudioRoute.routeDefault);
    }
    if (route == AudioRoute.routeBluetoothDeviceHfp) {
      return currentRoute == AudioRoute.routeBluetoothDeviceHfp;
    }
    if (route == AudioRoute.routeHeadset) {
      return currentRoute == AudioRoute.routeHeadset ||
          currentRoute == AudioRoute.routeHeadsetnomic;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final options = <AudioOutputOption>[
      const AudioOutputOption(
        route: AudioRoute.routeSpeakerphone,
        title: 'Speakerphone',
        subtitle: 'Device loudspeaker (hands-free)',
        icon: Icons.volume_up_rounded,
      ),
      const AudioOutputOption(
        route: AudioRoute.routeEarpiece,
        title: 'Phone Earpiece',
        subtitle: 'Hold phone to your ear (private mode)',
        icon: Icons.phone_in_talk_rounded,
      ),
      const AudioOutputOption(
        route: AudioRoute.routeBluetoothDeviceHfp,
        title: 'Bluetooth Audio',
        subtitle: 'AirPods, wireless earphones or car audio',
        icon: Icons.bluetooth_audio_rounded,
      ),
      if (currentRoute == AudioRoute.routeHeadset ||
          currentRoute == AudioRoute.routeHeadsetnomic)
        const AudioOutputOption(
          route: AudioRoute.routeHeadset,
          title: 'Wired Headphones',
          subtitle: 'Connected wired headset or aux cable',
          icon: Icons.headphones_rounded,
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Audio Output',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Switch where conversation audio plays',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  splashRadius: 20,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...options.map((option) {
              final isSelected = _isOptionSelected(option.route);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColor.primaryPink.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColor.primaryPink.withValues(alpha: 0.5)
                        : Colors.white.withValues(alpha: 0.1),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onSelect(option.route);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColor.primaryPink.withValues(alpha: 0.25)
                                : Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            option.icon,
                            color: isSelected ? AppColor.primaryPink : Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                option.subtitle,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              gradient: AppColor.brandGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
