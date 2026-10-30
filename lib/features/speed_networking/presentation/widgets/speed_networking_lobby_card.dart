import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingLobbyCard extends StatefulWidget {
  final SpeedNetworkingEventEntity event;

  const SpeedNetworkingLobbyCard({super.key, required this.event});

  @override
  State<SpeedNetworkingLobbyCard> createState() => _SpeedNetworkingLobbyCardState();
}

class _SpeedNetworkingLobbyCardState extends State<SpeedNetworkingLobbyCard> {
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
    final parsed = widget.event.startDateTime ??
        DateTime.tryParse(widget.event.scheduledStartTime)?.toLocal();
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
    if (event.formattedStartAt != null &&
        event.formattedStartAt!.trim().isNotEmpty) {
      return event.formattedStartAt!.trim();
    }
    final parsed = event.startDateTime ??
        DateTime.tryParse(event.scheduledStartTime)?.toLocal();
    if (parsed == null) return '';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final month = months[parsed.month - 1];
    final day = parsed.day;
    final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final minute = parsed.minute.toString().padLeft(2, '0');
    final ampm = parsed.hour >= 12 ? 'PM' : 'AM';
    return '$month $day, $hour:$minute $ampm';
  }

  String _formatFullEventSchedule(SpeedNetworkingEventEntity event) {
    if (event.formattedStartAt != null &&
        event.formattedStartAt!.trim().isNotEmpty) {
      final startStr = event.formattedStartAt!.trim();
      final end = event.endDateTime;
      if (end != null) {
        final endHour = end.hour % 12 == 0 ? 12 : end.hour % 12;
        final endMinute = end.minute.toString().padLeft(2, '0');
        final endAmpm = end.hour >= 12 ? 'PM' : 'AM';
        return '$startStr – $endHour:$endMinute $endAmpm';
      }
      return startStr;
    }

    final start = event.startDateTime;
    final end = event.endDateTime;
    if (start == null) {
      return event.scheduledStartTime.isNotEmpty
          ? event.scheduledStartTime
          : 'Schedule TBA';
    }

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final month = months[start.month - 1];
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
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final isPaidEvent = !event.isFree || event.ticketPrice > 0 || event.isPaid;
    final userPaid = event.userHasPaid;
    final priceText = event.ticketPrice > 0
        ? '₹${event.ticketPrice % 1 == 0 ? event.ticketPrice.toInt() : event.ticketPrice.toStringAsFixed(2)}'
        : 'Paid Event';

    final isLive = event.status.toLowerCase() == 'live' ||
        event.status.toLowerCase() == 'in_progress' ||
        event.status.toLowerCase() == 'active' ||
        event.status.toLowerCase() == 'started';

    final isUpcoming = !isLive &&
        event.scheduledStartTime.isNotEmpty &&
        _timeUntilStart > Duration.zero;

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
          Row(
            children: [
              if (isLive)
                _buildTag('🔴 LIVE NOW', AppColor.error)
              else if (isUpcoming)
                _buildTag('SCHEDULED', AppColor.primaryBlue)
              else
                _buildTag(event.status.toUpperCase(), AppColor.primaryBlue),
              if (event.circleRestricted) ...[
                const SizedBox(width: 8),
                _buildTag(
                  event.circleName?.isNotEmpty == true
                      ? event.circleName!
                      : 'Circle Only',
                  AppColor.warning,
                ),
              ],
              if (userPaid) ...[
                const SizedBox(width: 8),
                _buildTag('✓ Paid ($priceText)', AppColor.success),
              ] else if (isPaidEvent) ...[
                const SizedBox(width: 8),
                _buildTag(priceText, AppColor.primaryBlue),
              ] else ...[
                const SizedBox(width: 8),
                _buildTag('Free Event', AppColor.success),
              ],
              const Spacer(),
              const Icon(Icons.people_outline_rounded,
                  size: 20, color: AppColor.primaryBlue),
              const SizedBox(width: 4),
              Text('${event.participantsCount}',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            event.description,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: textSecondary,
              height: 1.4,
            ),
          ),

          // Scheduled Event Time Row (Always Visible)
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
                        'Session Schedule',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatFullEventSchedule(event),
                        style: TextStyle(
                          fontSize: 13,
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

          // Live Scheduled Countdown Banner (Visible while upcoming)
          if (isUpcoming) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.hourglass_top_rounded,
                      size: 24, color: Color(0xFF6366F1)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Starts in ${_formatDuration(_timeUntilStart)}',
                          style: TextStyle(
                            fontSize: 14,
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
                            style: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (event.isRegistered || userPaid)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColor.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 14, color: AppColor.success),
                          SizedBox(width: 4),
                          Text(
                            'Registered',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColor.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetaPill(
                Icons.timer_outlined,
                '${event.roundDurationSeconds ~/ 60}m per round',
                isDark,
              ),
              if (isPaidEvent)
                _buildMetaPill(
                  userPaid
                      ? Icons.check_circle_rounded
                      : Icons.confirmation_number_outlined,
                  userPaid ? 'Paid' : 'Ticket: $priceText',
                  isDark,
                ),
              _buildMetaPill(
                Icons.people_alt_outlined,
                '${event.participantsCount} Registered',
                isDark,
              ),
              if (event.isRegistered)
                _buildMetaPill(
                  Icons.verified_outlined,
                  'You\'re Registered',
                  isDark,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildMetaPill(IconData icon, String label, bool isDark) {
    final bg =
        isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textSecondary),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: textSecondary)),
        ],
      ),
    );
  }
}
