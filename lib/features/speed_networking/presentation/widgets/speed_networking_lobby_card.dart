import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingLobbyCard extends StatelessWidget {
  final SpeedNetworkingEventEntity event;

  const SpeedNetworkingLobbyCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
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
              _buildTag(event.status.toUpperCase(), AppColor.primaryBlue),
              if (event.circleRestricted) ...[
                const SizedBox(width: 8),
                _buildTag(event.circleName?.isNotEmpty == true ? event.circleName! : 'Circle Only', AppColor.warning),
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
              const Icon(Icons.people_outline_rounded, size: 20, color: AppColor.primaryBlue),
              const SizedBox(width: 4),
              Text('${event.participantsCount}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          Text(event.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: textPrimary, height: 1.3)),
          const SizedBox(height: 8),
          Text(event.description, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: textSecondary, height: 1.4)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetaPill(Icons.timer_outlined, '${event.roundDurationSeconds ~/ 60}m per round', isDark),
              _buildMetaPill(Icons.repeat_rounded, '${event.totalRounds} rounds', isDark),
              if (isPaidEvent)
                _buildMetaPill(
                  userPaid ? Icons.check_circle_rounded : Icons.confirmation_number_outlined,
                  userPaid ? 'Paid' : 'Ticket: $priceText',
                  isDark,
                ),
              if (event.isRegistered)
                _buildMetaPill(Icons.check_circle_outline_rounded, 'Registered', isDark),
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
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color, letterSpacing: 0.2),
      ),
    );
  }

  Widget _buildMetaPill(IconData icon, String label, bool isDark) {
    final bg = isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textSecondary),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: textSecondary)),
        ],
      ),
    );
  }
}
