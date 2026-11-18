import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingLobbyRulesCard extends StatelessWidget {
  final SpeedNetworkingEventEntity? event;

  const SpeedNetworkingLobbyRulesCard({super.key, this.event});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    final roundMinutes = event != null && event!.roundDurationSeconds > 0
        ? (event!.roundDurationSeconds / 60).ceil()
        : 3;

    final steps = [
      (
        icon: Icons.login_rounded,
        title: 'Join the Live Pool',
        desc:
            'Join once the event is live to start matching with active peers.',
      ),
      (
        icon: Icons.person_search_rounded,
        title: 'Match Preview & Continue',
        desc:
            'Review each matched peer profile card; tap Continue or wait for the timer to connect.',
      ),
      (
        icon: Icons.videocam_outlined,
        title: '1-on-1 Timed Video Rounds',
        desc:
            'Engage in focused $roundMinutes-minute video conversations without repeating anyone you met.',
      ),
      (
        icon: Icons.history_rounded,
        title: 'History & Follow-Up',
        desc:
            'View all peers you met in History and schedule P2P follow-ups anytime.',
      ),
    ];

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
          Text(
            'How Speed Collaboration Works',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _buildRuleRow(
              stepNumber: i + 1,
              icon: steps[i].icon,
              title: steps[i].title,
              desc: steps[i].desc,
              isDark: isDark,
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Note: A minimum 2-minute connection is required to log a P2P meeting and earn Life Impact and Coins.',
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColor.darkTextSecondary
                  : AppColor.lightTextSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleRow({
    required int stepNumber,
    required IconData icon,
    required String title,
    required String desc,
    required bool isDark,
  }) {
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColor.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColor.primaryBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$stepNumber. $title',
                style: AppTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: AppTypography.bodySmall.copyWith(
                  color: textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
