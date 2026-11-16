import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingBlockConfirmDialog extends StatelessWidget {
  final String peerName;
  final VoidCallback onConfirm;

  const SpeedNetworkingBlockConfirmDialog({
    super.key,
    required this.peerName,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required String peerName,
    required VoidCallback onConfirm,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => SpeedNetworkingBlockConfirmDialog(
        peerName: peerName,
        onConfirm: () {
          Navigator.of(ctx).pop();
          onConfirm();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColor.darkSurface : AppColor.white;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return AlertDialog(
      backgroundColor: dialogBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColor.error.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.block_outlined,
              color: AppColor.error,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Block $peerName?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        'You will skip $peerName immediately and never be matched with them in current or future Speed Collaboration events.\n\nThis block only applies to Speed Networking events and does not block them anywhere else in the app.',
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          height: 1.45,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.error,
            foregroundColor: AppColor.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Block & Skip',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
