import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../../domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingLobbyCard extends StatefulWidget {
  final SpeedNetworkingEventEntity event;

  const SpeedNetworkingLobbyCard({super.key, required this.event});

  @override
  State<SpeedNetworkingLobbyCard> createState() =>
      _SpeedNetworkingLobbyCardState();
}

class _SpeedNetworkingLobbyCardState extends State<SpeedNetworkingLobbyCard> {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  Timer? _countdownTimer;
  Duration _timeUntilStart = Duration.zero;

  @override
  void initState() {
    super.initState();
    _calculateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        _calculateCountdown();
      }
    });
  }

  @override
  void didUpdateWidget(covariant SpeedNetworkingLobbyCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.event.scheduledStartTime != widget.event.scheduledStartTime ||
        oldWidget.event.formattedStartAt != widget.event.formattedStartAt) {
      _calculateCountdown();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _calculateCountdown() {
    final parsed =
        widget.event.startDateTime ??
        AppDateFormatter.parseEventDateTime(widget.event.scheduledStartTime);
    if (parsed == null) {
      _timeUntilStart = Duration.zero;
      return;
    }
    final diff = parsed.difference(DateTime.now());
    setState(() {
      _timeUntilStart = diff.isNegative ? Duration.zero : diff;
    });
  }

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return 'Starting soon';
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
  }

  String _formatScheduledDate(SpeedNetworkingEventEntity event) {
    final parsed =
        event.startDateTime ??
        AppDateFormatter.parseEventDateTime(event.scheduledStartTime);
    if (parsed == null) return '';
    final month = _months[parsed.month - 1];
    final day = parsed.day;
    final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final minute = parsed.minute.toString().padLeft(2, '0');
    final ampm = parsed.hour >= 12 ? 'PM' : 'AM';
    return '$month $day, $hour:$minute $ampm';
  }

  String _formatFullEventSchedule(SpeedNetworkingEventEntity event) {
    final start = event.startDateTime;
    final end = event.endDateTime;
    if (start == null) {
      return event.scheduledStartTime.isNotEmpty
          ? event.scheduledStartTime
          : 'Schedule TBA';
    }

    final month = _months[start.month - 1];
    final day = start.day;
    final startHour = start.hour % 12 == 0 ? 12 : start.hour % 12;
    final startMinute = start.minute.toString().padLeft(2, '0');
    final startAmpm = start.hour >= 12 ? 'PM' : 'AM';

    if (end != null) {
      final endHour = end.hour % 12 == 0 ? 12 : end.hour % 12;
      final endMinute = end.minute.toString().padLeft(2, '0');
      final endAmpm = end.hour >= 12 ? 'PM' : 'AM';
      return '$day $month ${start.year}, $startHour:$startMinute $startAmpm – $endHour:$endMinute $endAmpm';
    }

    return '$day $month ${start.year}, $startHour:$startMinute $startAmpm';
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final isEnded = event.isEndedByTimeOrStatus;
    final isLive =
        !isEnded &&
        (event.isStartedByTime ||
            event.status.toLowerCase() == 'live' ||
            event.status.toLowerCase() == 'in_progress' ||
            event.status.toLowerCase() == 'active' ||
            event.status.toLowerCase() == 'started');

    final isUpcoming =
        !isEnded &&
        !isLive &&
        (event.scheduledStartTime.isNotEmpty || _timeUntilStart > Duration.zero);

    final bannerUrl = event.bannerUrl.trim();
    final roundMinutes = event.roundDurationSeconds > 0
        ? (event.roundDurationSeconds / 60).ceil()
        : 3;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bannerUrl.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: bannerUrl,
                height: 156,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (isEnded)
                _buildTag('ENDED', AppColor.error)
              else if (isLive)
                _buildTag('LIVE NOW', AppColor.error, showDot: true)
              else if (isUpcoming)
                _buildTag('UPCOMING', AppColor.primaryBlue)
              else
                _buildTag(event.status.toUpperCase(), AppColor.primaryBlue),
              if (event.circleRestricted)
                _buildTag(
                  event.circleName?.isNotEmpty == true
                      ? event.circleName!
                      : 'Circle Only',
                  AppColor.warning,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title.isNotEmpty ? event.title : 'Speed Collaboration',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: textPrimary,
              height: 1.3,
            ),
          ),
          if (event.description.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              event.description.trim(),
              style: AppTypography.bodyMedium.copyWith(
                color: textSecondary,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColor.darkSurfaceSubtle
                  : AppColor.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: border.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  size: 20,
                  color: AppColor.primaryBlue,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Event Schedule',
                        style: AppTypography.labelSmall.copyWith(
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatFullEventSchedule(event),
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isUpcoming && _timeUntilStart > Duration.zero) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(
                  alpha: isDark ? 0.14 : 0.08,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColor.primaryBlue.withValues(alpha: 0.28),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    size: 22,
                    color: AppColor.primaryBlue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Starts in ${_formatDuration(_timeUntilStart)}',
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (event.scheduledStartTime.isNotEmpty ||
                            (event.formattedStartAt != null &&
                                event.formattedStartAt!.isNotEmpty)) ...[
                          const SizedBox(height: 2),
                          Text(
                            _formatScheduledDate(event),
                            style: AppTypography.bodySmall.copyWith(
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetaPill(
                Icons.timer_outlined,
                '${roundMinutes}m per round',
                isDark,
              ),
              if (event.totalRounds > 0)
                _buildMetaPill(
                  Icons.repeat_rounded,
                  '${event.totalRounds} Rounds',
                  isDark,
                ),
              if (event.breakDurationSeconds > 0)
                _buildMetaPill(
                  Icons.coffee_outlined,
                  '${event.breakDurationSeconds}s break',
                  isDark,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color color, {bool showDot = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: AppTypography.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaPill(IconData icon, String label, bool isDark) {
    final bg = isDark
        ? AppColor.darkSurfaceSubtle
        : AppColor.lightSurfaceSubtle;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: textSecondary),
          ),
        ],
      ),
    );
  }
}
