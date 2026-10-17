import 'package:flutter/material.dart';

class SpeedNetworkingCameraOffPlaceholder extends StatelessWidget {
  const SpeedNetworkingCameraOffPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: const Icon(Icons.videocam_off_outlined, size: 28, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          const Text('Your Camera is Off', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white70)),
        ],
      ),
    );
  }
}
