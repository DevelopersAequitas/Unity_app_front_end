import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class EmptyAddressPrompt extends StatelessWidget {
  final VoidCallback onSelectOnMap;
  final VoidCallback onAddManual;

  const EmptyAddressPrompt({
    super.key,
    required this.onSelectOnMap,
    required this.onAddManual,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final secondaryTextColor = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final surfaceColor = isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.location_on_outlined, color: primaryColor, size: 24),
          ),
          const SizedBox(height: 10),
          Text(
            'No Delivery Address Selected',
            style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: primaryTextColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose your location on map or enter details manually to continue',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(color: secondaryTextColor),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSelectOnMap,
                  icon: const Icon(Icons.my_location_rounded, size: 16),
                  label: Text('Choose on Map', style: AppTypography.bodySmall.copyWith(fontSize: 12, fontWeight: FontWeight.w500)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAddManual,
                  icon: const Icon(Icons.edit_note_rounded, size: 17),
                  label: Text('Enter Manually', style: AppTypography.bodySmall.copyWith(fontSize: 12, fontWeight: FontWeight.w500)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryTextColor,
                    side: BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
