import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class AiChatbotRecordingBar extends StatelessWidget {
  final int recordSeconds;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  const AiChatbotRecordingBar({
    super.key,
    required this.recordSeconds,
    required this.onCancel,
    required this.onSend,
  });

  String _formatDuration(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Row(
      children: [
        GestureDetector(
          onTap: onCancel,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColor.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.delete_outline,
              size: 20,
              color: AppColor.error,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColor.error,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _formatDuration(recordSeconds),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColor.error,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Recording voice message...',
            style: AppTypography.bodySmall.copyWith(color: textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onSend,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColor.primaryBlue,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Icon(
                Icons.send_outlined,
                size: 20,
                color: AppColor.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

