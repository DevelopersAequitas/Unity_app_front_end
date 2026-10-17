import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingWaitingView extends StatelessWidget {
  final bool isSwitching;
  final String channelId;
  final String? statusMessage;

  const SpeedNetworkingWaitingView({
    super.key,
    required this.isSwitching,
    required this.channelId,
    this.statusMessage,
  });

  String _sanitizeStatus() {
    if (statusMessage != null && !statusMessage!.toLowerCase().contains('agora')) {
      return statusMessage!;
    }
    return 'You will be connected to another member for a 1-on-1 networking round.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final surfaceSubtle = isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Center(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.95, end: 1.05),
              duration: const Duration(milliseconds: 1400),
              curve: Curves.easeInOut,
              builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryPink.withValues(alpha: 0.35),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.people_alt_outlined, size: 36, color: AppColor.primaryPink),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isSwitching ? 'Finding Next Peer...' : 'Searching for a Peer...',
              style: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              _sanitizeStatus(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.w400, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              constraints: const BoxConstraints(maxWidth: 240),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: surfaceSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(color: AppColor.primaryPink, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Table Room: $channelId',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textSecondary, fontSize: 12, fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
