import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_order_entity.dart';
import '../../domain/entities/store_tracking_entity.dart';

class OrderTrackingSheet extends StatelessWidget {
  final StoreTrackingEntity? tracking;
  final StoreOrderEntity order;

  const OrderTrackingSheet({super.key, this.tracking, required this.order});

  List<StoreTrackingStepEntity> _resolveSteps() {
    if (tracking != null && tracking!.steps.isNotEmpty) return tracking!.steps;
    final s = (tracking?.currentStatus.isNotEmpty == true ? tracking!.currentStatus : order.status).toUpperCase();
    final c = s != 'PLACED', sh = s == 'SHIPPED' || s == 'OUT_FOR_DELIVERY' || s == 'DELIVERED';
    final out = s == 'OUT_FOR_DELIVERY' || s == 'DELIVERED', d = s == 'DELIVERED';
    return [
      StoreTrackingStepEntity(status: 'PLACED', title: 'Order Placed', description: 'Order confirmed and coins redeemed', timestamp: order.createdAt, isCompleted: true),
      StoreTrackingStepEntity(status: 'CONFIRMED', title: 'Order Processing', description: c ? 'Verified & packaged by merchant' : 'Waiting for merchant verification', isCompleted: c),
      StoreTrackingStepEntity(status: 'SHIPPED', title: 'Dispatched & In Transit', description: sh ? 'Handed over to delivery partner' : 'Preparing for dispatch', isCompleted: sh),
      StoreTrackingStepEntity(status: 'OUT_FOR_DELIVERY', title: 'Out for Delivery', description: out ? 'Courier is on the way' : 'Expected soon', isCompleted: out),
      StoreTrackingStepEntity(status: 'DELIVERED', title: 'Delivered', description: d ? 'Delivered to address' : 'Awaiting delivery', isCompleted: d),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final primary = Theme.of(context).colorScheme.primary;
    final steps = _resolveSteps();
    final courier = tracking?.courierName ?? (order.deliveryType == 'PICKUP' ? 'Self Pickup Point' : 'Standard Express');
    final waybill = tracking?.trackingNumber ?? (order.orderNumber.isNotEmpty ? 'TRK-${order.orderNumber}' : null);

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: textSec.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Live Order Tracking', style: AppTypography.titleMedium.copyWith(color: textPri, fontWeight: FontWeight.w500)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(order.status.replaceAll('_', ' '), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: primary)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Courier: $courier${waybill != null ? ' • Waybill: $waybill' : ''}', style: TextStyle(fontSize: 12, color: textSec)),
          const SizedBox(height: 20),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: steps.length,
              itemBuilder: (_, i) {
                final s = steps[i], isLast = i == steps.length - 1;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(s.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked, size: 20, color: s.isCompleted ? primary : textSec.withValues(alpha: 0.5)),
                        if (!isLast) Container(width: 2, height: 38, color: s.isCompleted ? primary : textSec.withValues(alpha: 0.2)),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.title, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500, color: s.isCompleted ? textPri : textSec)),
                            if (s.description != null) Text(s.description!, style: TextStyle(fontSize: 11, color: textSec, height: 1.3)),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
