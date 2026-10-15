import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_address_entity.dart';

class OrderDetailAddressCard extends StatelessWidget {
  final StoreAddressEntity? address;
  final String deliveryType;

  const OrderDetailAddressCard({super.key, this.address, required this.deliveryType});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    final isPickup = deliveryType.toUpperCase().contains('PICKUP');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isPickup ? Icons.storefront_outlined : Icons.location_on_outlined, size: 20, color: textPri),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isPickup ? 'Pickup Point' : 'Delivery Address',
                  style: AppTypography.titleMedium.copyWith(color: textPri),
                ),
              ),
              if (address != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    address!.addressType.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(fontSize: 10, fontWeight: FontWeight.w500, color: textSec),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (address != null) ...[
            if (address!.fullName.isNotEmpty)
              Text(
                '${address!.fullName} ${address!.phone.isNotEmpty ? "• ${address!.phone}" : ""}',
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPri),
              ),
            const SizedBox(height: 4),
            Text(_buildAddressLines(address!), style: AppTypography.bodySmall.copyWith(color: textSec, height: 1.4)),
          ] else ...[
            Text(
              isPickup ? 'Peers Campus Hub Pickup' : 'Standard Doorstep Delivery',
              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPri),
            ),
            const SizedBox(height: 4),
            Text(
              isPickup
                  ? 'Please show your order takeaway OTP / QR at the pickup hub.'
                  : 'Delivering to your registered account address.',
              style: AppTypography.bodySmall.copyWith(color: textSec),
            ),
          ],
        ],
      ),
    );
  }

  String _buildAddressLines(StoreAddressEntity a) {
    final parts = <String>[];
    if (a.addressLine1.isNotEmpty) parts.add(a.addressLine1);
    if (a.addressLine2 != null && a.addressLine2!.isNotEmpty) parts.add(a.addressLine2!);
    if (a.landmark != null && a.landmark!.isNotEmpty) parts.add('Near ${a.landmark!}');
    final cityStatePin = [
      if (a.city.isNotEmpty) a.city,
      if (a.state.isNotEmpty) a.state,
      if (a.pincode.isNotEmpty) a.pincode,
    ].join(', ');
    if (cityStatePin.isNotEmpty) parts.add(cityStatePin);
    return parts.join('\n');
  }
}
