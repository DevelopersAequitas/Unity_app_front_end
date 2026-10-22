import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingLobbyRulesCard extends StatelessWidget {
  const SpeedNetworkingLobbyRulesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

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
            'How Speed Networking Works',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildRuleRow(
            Icons.person_pin_outlined,
            'Strict 1-on-1 Pairing',
            'Connect privately with one fellow peer at a time.',
            isDark,
          ),
          const SizedBox(height: 12),
          _buildRuleRow(
            Icons.swap_horiz_rounded,
            'Non-Repeating Matches',
            'Every round pairs you with a new, unseen participant.',
            isDark,
          ),
          const SizedBox(height: 12),
          _buildRuleRow(
            Icons.av_timer_rounded,
            'Automated Round Transitions',
            'Calls rotate smoothly or on demand when you are ready.',
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildRuleRow(
    IconData icon,
    String title,
    String desc,
    bool isDark,
  ) {
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColor.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: AppColor.primaryBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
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
