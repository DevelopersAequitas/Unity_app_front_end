import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingTopBar extends StatelessWidget {
  final String title;
  final int round;
  final int remainingSeconds;
  final VoidCallback onExit;

  const SpeedNetworkingTopBar({
    super.key,
    required this.title,
    required this.round,
    required this.remainingSeconds,
    required this.onExit,
  });

  String _formatTimer(int totalSeconds) {
    final m = totalSeconds ~/ 60, s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrgent = remainingSeconds <= 30;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColor.badgePinkBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColor.primaryPink.withValues(alpha: 0.2), width: 1),
                      ),
                      child: Text(
                        'Round #$round',
                        style: const TextStyle(color: AppColor.primaryPink, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('1-on-1 Speed Networking', style: TextStyle(color: textSecondary, fontSize: 11, fontWeight: FontWeight.w400)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isUrgent ? AppColor.badgePinkBg : AppColor.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isUrgent ? AppColor.primaryPink : AppColor.success, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.alarm_outlined, size: 15, color: isUrgent ? AppColor.primaryPink : AppColor.success),
                const SizedBox(width: 4),
                Text(
                  _formatTimer(remainingSeconds),
                  style: TextStyle(color: isUrgent ? AppColor.primaryPink : AppColor.success, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 20),
            color: textSecondary,
            onPressed: onExit,
          ),
        ],
      ),
    );
  }
}
