import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';

class SpeedNetworkingCompletedStatsCard extends StatelessWidget {
  final int peersCount;
  final int impactCount;
  final String formattedCoins;

  const SpeedNetworkingCompletedStatsCard({
    super.key,
    required this.peersCount,
    required this.impactCount,
    required this.formattedCoins,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.white;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(child: _StatColumn(value: '$peersCount', label: 'Peers Joined', textPrimary: textPrimary, textSecondary: textSecondary)),
            VerticalDivider(width: 12, thickness: 1, color: border),
            Expanded(child: _StatColumn(value: '+$impactCount', label: 'Lives Impacted', textPrimary: textPrimary, textSecondary: textSecondary)),
            VerticalDivider(width: 12, thickness: 1, color: border),
            Expanded(child: _StatColumn(value: '+$formattedCoins', label: 'Coins Earned', textPrimary: textPrimary, textSecondary: textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  final Color textPrimary;
  final Color textSecondary;
  const _StatColumn({required this.value, required this.label, required this.textPrimary, required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: textPrimary),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w400, color: textSecondary),
        ),
      ],
    );
  }
}
