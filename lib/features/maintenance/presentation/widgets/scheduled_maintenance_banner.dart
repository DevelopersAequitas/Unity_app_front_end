import 'dart:async';
import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import '../../data/models/maintenance_model.dart';
import '../../services/maintenance_service.dart';

/// In-app warning banner shown at the top of the Home feed when maintenance is scheduled.
/// Displays a live ticking countdown to start_time. When start_time arrives,
/// the app automatically transitions to the active MaintenanceScreen.
class ScheduledMaintenanceBanner extends StatefulWidget {
  const ScheduledMaintenanceBanner({super.key});

  @override
  State<ScheduledMaintenanceBanner> createState() =>
      _ScheduledMaintenanceBannerState();
}

class _ScheduledMaintenanceBannerState
    extends State<ScheduledMaintenanceBanner> {
  Timer? _ticker;
  bool _isDismissedForSession = false;

  @override
  void initState() {
    super.initState();

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final model = MaintenanceService.instance.currentMaintenance;
      if (model != null && model.isScheduled) {
        if (model.remainingUntilStart <= Duration.zero) {
          // Time reached -> MaintenanceService auto-transitions
          setState(() {});
        } else {
          setState(() {});
        }
      }
    });

    MaintenanceService.instance.maintenanceNotifier.addListener(
      _onStateChanged,
    );
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    MaintenanceService.instance.maintenanceNotifier.removeListener(
      _onStateChanged,
    );
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MaintenanceModel?>(
      valueListenable: MaintenanceService.instance.maintenanceNotifier,
      builder: (context, model, _) {
        if (model == null || !model.isScheduled || _isDismissedForSession) {
          return const SizedBox.shrink();
        }

        final remaining = model.remainingUntilStart;
        final formattedCountdown = _formatRemainingCountdown(remaining);

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB), // Soft amber background
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD97706).withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amber alert clock icon
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.access_time_filled_rounded,
                        color: Color(0xFFD97706),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Title & Description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            model.title,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF92400E),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            model.message,
                            style: AppTypography.bodySmall.copyWith(
                              color: const Color(0xFFB45309),
                              fontSize: 12.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Dismiss icon for current session
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Color(0xFFB45309),
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      splashRadius: 18,
                      onPressed: () {
                        setState(() {
                          _isDismissedForSession = true;
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Bottom Countdown & Window Bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(13),
                    bottomRight: Radius.circular(13),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Live Countdown Chip
                    Row(
                      children: [
                        const Icon(
                          Icons.hourglass_top_rounded,
                          size: 14,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Starts in $formattedCountdown',
                          style: AppTypography.labelSmall.copyWith(
                            color: const Color(0xFF92400E),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),

                    // Window info if available
                    if (model.formattedWindow.isNotEmpty)
                      Flexible(
                        child: Text(
                          model.formattedWindow,
                          style: AppTypography.labelSmall.copyWith(
                            color: const Color(0xFFB45309),
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatRemainingCountdown(Duration duration) {
    if (duration <= Duration.zero) return '00:00';

    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (days > 0) {
      return '${days}d ${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m';
    } else if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    } else {
      return '${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    }
  }
}
