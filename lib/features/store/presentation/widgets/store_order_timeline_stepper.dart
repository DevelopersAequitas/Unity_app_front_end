import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class StoreOrderTimelineStepper extends StatelessWidget {
  final String status;
  const StoreOrderTimelineStepper({super.key, required this.status});

  static const List<(String, IconData)> _steps = [
    ('Placed', Icons.receipt_long_outlined), ('Confirmed', Icons.inventory_2_outlined),
    ('Dispatched', Icons.local_shipping_outlined), ('Out for Delivery', Icons.delivery_dining_outlined),
    ('Delivered', Icons.home_outlined),
  ];

  int _currentIndex(String s) {
    final u = s.toUpperCase().replaceAll('-', '_');
    if (u == 'DELIVERED' || u.contains('RETURN') || u == 'COMPLETED') return 4;
    if (u == 'OUT_FOR_DELIVERY') return 3;
    if (u == 'SHIPPED' || u == 'DISPATCHED' || u == 'IN_TRANSIT') return 2;
    if (u == 'CONFIRMED' || u == 'PROCESSING' || u == 'PAID' || u.contains('PREPAR')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final normStatus = status.toUpperCase().replaceAll('-', '_');
    final isCancelled = normStatus == 'CANCELLED' || normStatus == 'FAILED';
    final activeStep = _currentIndex(status);

    if (isCancelled) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
        child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColor.error.withValues(alpha: 0.12), shape: BoxShape.circle), child: const Icon(Icons.cancel_outlined, color: AppColor.error, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Order Cancelled', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: textPri)),
            const SizedBox(height: 2),
            Text('This order was cancelled. Debited coins were refunded.', style: TextStyle(fontSize: 11, color: textSec, fontWeight: FontWeight.w400)),
          ])),
        ]),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Order Progress', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPri)),
          Text(_steps[activeStep].$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColor.primaryPink)),
        ]),
        const SizedBox(height: 16),
        Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_steps.length * 2 - 1, (index) {
              if (index.isOdd) {
                final isDone = (index ~/ 2) < activeStep;
                return Expanded(
                  child: Container(
                    height: 2.5,
                    margin: const EdgeInsets.only(top: 13),
                    decoration: BoxDecoration(
                      color: isDone ? AppColor.primaryPink : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }
              final stepIdx = index ~/ 2;
              final isCompleted = stepIdx < activeStep;
              final isCurrent = stepIdx == activeStep;
              final (name, icon) = _steps[stepIdx];
              final nodeColor = (isCompleted || isCurrent) ? AppColor.primaryPink : textSec.withValues(alpha: 0.4);

              return SizedBox(
                width: 54,
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isCompleted ? AppColor.primaryPink : (isCurrent ? AppColor.primaryPink.withValues(alpha: 0.15) : (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle)),
                        shape: BoxShape.circle,
                        border: Border.all(color: nodeColor, width: isCurrent ? 2 : 1),
                      ),
                      child: Icon(isCompleted ? Icons.check_rounded : icon, size: 14, color: isCompleted ? Colors.white : nodeColor),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 24,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(fontSize: 9.5, fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400, color: isCurrent ? AppColor.primaryPink : textSec, height: 1.15),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
