import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingCallTopBar extends StatelessWidget {
  final int currentRound;
  final int totalRounds;
  final int secondsRemaining;
  final VoidCallback onLeave;

  const SpeedNetworkingCallTopBar({
    super.key,
    required this.currentRound,
    required this.totalRounds,
    required this.secondsRemaining,
    required this.onLeave,
  });

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final isWarning = secondsRemaining <= 30;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Round $currentRound of $totalRounds',
              style: const TextStyle(
                color: AppColor.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: isWarning
                  ? AppColor.error.withValues(alpha: 0.85)
                  : AppColor.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: isWarning ? AppColor.white : AppColor.white,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatTime(secondsRemaining),
                  style: const TextStyle(
                    color: AppColor.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onLeave,
            icon: const Icon(Icons.close_rounded, color: AppColor.white, size: 24),
            style: IconButton.styleFrom(
              backgroundColor: AppColor.black.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
