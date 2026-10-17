import 'package:flutter/material.dart';
import 'package:unity_app/core/constants/app_colors.dart';
import 'package:unity_app/features/events/domain/entities/speed_networking_event_details_entity.dart';

class SpeedNetworkingEventCard extends StatelessWidget {
  final SpeedNetworkingEventDetailsEntity event;
  final VoidCallback onJoin;

  const SpeedNetworkingEventCard({
    super.key,
    required this.event,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final roundMins = (event.roundDurationSeconds / 60).round();
    final canJoin = event.isLive;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusBadge(event.status),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          if (event.description != null && event.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              event.description!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 20),
          _buildInfoRow(
            Icons.timer_outlined,
            '$roundMins Mins',
            '1-on-1 networking per round',
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.people_outline,
            '${event.totalRounds} Rounds',
            'Automated 1-on-1 rotations',
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.video_call_outlined,
            'HD Video & Audio',
            'Powered by Agora RTC',
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: canJoin ? onJoin : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                canJoin
                    ? 'Enter Speed Networking Lobby'
                    : 'Event Scheduled (Lobby Not Open)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isLive = status == 'in_progress' || status == 'lobby_open';
    final label = isLive ? 'LIVE SESSION' : 'SCHEDULED';
    final color = isLive ? AppColors.success : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
