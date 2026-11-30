import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_pill_button.dart';

class SpeedNetworkingEmptyView extends StatelessWidget {
  final VoidCallback? onRefresh;
  final VoidCallback? onBack;
  final VoidCallback? onHistory;
  final String? title;
  final String? message;

  const SpeedNetworkingEmptyView({
    super.key,
    this.onRefresh,
    this.onBack,
    this.onHistory,
    this.title,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Speed Networking Badge
            SvgPicture.asset(
              'assets/icons-svg/speed_networking_2d.svg',
              width: 110,
              height: 110,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.primaryBlue.withValues(
                    alpha: isDark ? 0.16 : 0.08,
                  ),
                  border: Border.all(
                    color: AppColor.primaryBlue.withValues(
                      alpha: isDark ? 0.35 : 0.2,
                    ),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryBlue.withValues(
                        alpha: isDark ? 0.12 : 0.06,
                      ),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 44,
                    color: AppColor.primaryBlue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              title ?? 'No Live Speed Networking',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: textPrimary,
                letterSpacing: -0.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),

            // Message
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message ??
                'There are no active Speed Networking events live right now. Stay tuned for upcoming scheduled events!',
                style: AppTypography.bodyMedium.copyWith(
                  color: textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 28),

            // Actions
            if (onRefresh != null) ...[
              PrimaryPillButton(
                label: 'Check Again',
                iconData: Icons.refresh_rounded,
                height: 46,
                onPressed: onRefresh,
              ),
              const SizedBox(height: 12),
            ],

            OutlinedButton.icon(
              onPressed:
                  onHistory ??
                  () => AppRouter.toSpeedNetworkingHistory(context),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('Past Collaborations History'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (onBack != null)
              TextButton.icon(
                onPressed: onBack,
                style: TextButton.styleFrom(
                  foregroundColor: textSecondary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.event_outlined, size: 18),
                label: const Text(
                  'Explore Events',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
