import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';

class SpeedNetworkingWaitingView extends StatefulWidget {
  final int attendeesCount;
  final String message;
  final VoidCallback onLeave;

  const SpeedNetworkingWaitingView({
    super.key,
    required this.attendeesCount,
    required this.message,
    required this.onLeave,
  });

  @override
  State<SpeedNetworkingWaitingView> createState() => _SpeedNetworkingWaitingViewState();
}

class _SpeedNetworkingWaitingViewState extends State<SpeedNetworkingWaitingView> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final scale = 1.0 + (_pulseController.value * 0.25);
                final alpha = (1.0 - _pulseController.value) * 0.4;
                return Container(
                  width: 120 * scale,
                  height: 120 * scale,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColor.primaryBlue.withValues(alpha: alpha)),
                  child: Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColor.primaryBlue),
                      child: const Icon(Icons.radar_rounded, color: AppColor.white, size: 32),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            Text('Looking for an available peer...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: textPrimary), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(widget.message, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: textSecondary), textAlign: TextAlign.center),
            if (widget.attendeesCount > 0) ...[
              const SizedBox(height: 16),
              Text('${widget.attendeesCount} peers active in session', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColor.primaryBlue)),
            ],
            const SizedBox(height: 32),
            PrimaryPillButton(
              label: 'Leave Waiting Room',
              isOutlined: true,
              width: 220,
              height: 44,
              onPressed: widget.onLeave,
            ),
          ],
        ),
      ),
    );
  }
}
