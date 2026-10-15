import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_address_entity.dart';

class DeliveryAddressCard extends StatelessWidget {
  final StoreAddressEntity address;
  final bool isSelected;
  final VoidCallback onSelect;

  const DeliveryAddressCard({
    super.key,
    required this.address,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final borderColor = isSelected ? primaryColor : (isDark ? AppColor.darkBorder : AppColor.lightBorder);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? primaryColor.withValues(alpha: isDark ? 0.08 : 0.04) : surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1.0),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: isSelected ? primaryColor : textSec,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(address.fullName, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPri), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                            child: Text('DEFAULT', style: AppTypography.labelSmall.copyWith(color: primaryColor, fontWeight: FontWeight.w500, fontSize: 10)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(address.formattedAddress, style: AppTypography.bodySmall.copyWith(color: textSec, height: 1.35)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.phone_outlined, size: 13, color: textSec),
                        const SizedBox(width: 4),
                        Text(address.phone, style: AppTypography.bodySmall.copyWith(color: textSec, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
