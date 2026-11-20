import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_address_entity.dart';
import '../../domain/entities/store_pickup_point_entity.dart';
import 'delivery_address_card.dart';
import 'empty_address_prompt.dart';

class CheckoutDeliverySelector extends StatelessWidget {
  final String deliveryType;
  final ValueChanged<String> onTypeChanged;
  final List<StoreAddressEntity> addresses;
  final String? selectedAddressId;
  final ValueChanged<String> onAddressSelected;
  final VoidCallback onAddAddress;
  final VoidCallback? onSelectOnMap;
  final List<StorePickupPointEntity> pickupPoints;
  final String? selectedPickupPointId;
  final ValueChanged<String> onPickupSelected;

  const CheckoutDeliverySelector({
    super.key, required this.deliveryType, required this.onTypeChanged,
    required this.addresses, this.selectedAddressId, required this.onAddressSelected,
    required this.onAddAddress, this.onSelectOnMap, required this.pickupPoints,
    this.selectedPickupPointId, required this.onPickupSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor, width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: _toggleOption('DELIVERY', 'Doorstep Delivery', Icons.local_shipping_rounded, borderColor, isDark)),
            const SizedBox(width: 8),
            Expanded(child: _toggleOption('PICKUP', 'Hub Pickup', Icons.storefront_outlined, borderColor, isDark)),
          ]),
          const SizedBox(height: 16),
          if (deliveryType == 'DELIVERY') _buildAddressSection(isDark, primaryColor) else _buildPickupSection(),
        ],
      ),
    );
  }

  Widget _toggleOption(String type, String label, IconData icon, Color border, bool isDark) {
    final isSelected = deliveryType == type;
    const activeColor = AppColor.primaryPink;
    final dimColor = isDark ? AppColor.darkTextSecondary.withValues(alpha: 0.6) : AppColor.lightTextSecondary.withValues(alpha: 0.7);

    return InkWell(
      onTap: () => onTypeChanged(type),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? activeColor : border.withValues(alpha: 0.4), width: isSelected ? 1.5 : 1.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: isSelected ? activeColor : dimColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? activeColor : dimColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressSection(bool isDark, Color primary) {
    if (addresses.isEmpty) {
      return EmptyAddressPrompt(onSelectOnMap: onSelectOnMap ?? onAddAddress, onAddManual: onAddAddress);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Select Delivery Address', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary)),
            TextButton.icon(
              onPressed: onAddAddress,
              icon: Icon(Icons.add_rounded, size: 16, color: primary),
              label: Text('Add New', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: primary)),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...addresses.map((a) => DeliveryAddressCard(address: a, isSelected: a.id == selectedAddressId, onSelect: () => onAddressSelected(a.id))),
      ],
    );
  }

  Widget _buildPickupSection() {
    return Column(
      children: pickupPoints.map((p) {
        final isSelected = p.id == selectedPickupPointId;
        return ListTile(
          onTap: () => onPickupSelected(p.id),
          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
          subtitle: Text(p.address, style: const TextStyle(fontSize: 11)),
          trailing: Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? AppColor.primaryPink : null, size: 20),
        );
      }).toList(),
    );
  }
}
