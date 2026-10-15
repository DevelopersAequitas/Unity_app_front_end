import 'package:flutter/material.dart';
import '../services/shorebird_update_service.dart';
import '../theme/app_color.dart';

class ShorebirdUpdateBanner extends StatelessWidget {
  final ShorebirdState state;
  final VoidCallback onDismiss;

  const ShorebirdUpdateBanner({
    super.key,
    required this.state,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final isRestart = state.isRestartRequired;

    return Container(
      margin: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRestart
              ? AppColor.success.withValues(alpha: 0.4)
              : AppColor.primaryBlue.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isRestart
                  ? AppColor.success.withValues(alpha: 0.15)
                  : AppColor.primaryBlue.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isRestart ? Icons.check_circle_outline : Icons.sync,
              color: isRestart ? AppColor.success : AppColor.primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isRestart ? 'Update Ready' : 'Downloading Update...',
                  style: const TextStyle(
                    color: AppColor.darkTextPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isRestart
                      ? 'Restart app (or close & reopen) to apply changes.'
                      : 'Fetching latest patch in background.',
                  style: const TextStyle(
                    color: AppColor.darkTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (isRestart) ...[
            const SizedBox(width: 8),
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: () {
                  ShorebirdUpdateService.instance.restartApp();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.success,
                  foregroundColor: AppColor.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Restart',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(
              Icons.close,
              color: AppColor.darkTextSecondary,
              size: 20,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
