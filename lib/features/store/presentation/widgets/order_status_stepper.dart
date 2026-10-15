import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class OrderStatusStepper extends StatelessWidget {
  final String status;

  const OrderStatusStepper({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final norm = status.trim().toUpperCase().replaceAll('-', '_');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    if (norm == 'CANCELLED' || norm == 'FAILED' || norm == 'REFUNDED') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColor.error.withValues(alpha: isDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColor.error.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cancel_outlined, size: 14, color: AppColor.error),
            const SizedBox(width: 6),
            Text(
              norm == 'REFUNDED' ? 'Order Cancelled • Refunded' : 'Order Cancelled',
              style: AppTypography.labelSmall.copyWith(fontSize: 11, fontWeight: FontWeight.w500, color: AppColor.error),
            ),
          ],
        ),
      );
    }

    final int currentStep = _getStep(norm);
    const steps = ['Placed', 'Processing', 'Shipped', 'Delivered'];

    return Column(
      children: [
        Row(
          children: List.generate(steps.length * 2 - 1, (index) {
            if (index.isOdd) {
              final stepBefore = index ~/ 2;
              final isPassed = stepBefore < currentStep;
              return Expanded(
                child: Container(
                  height: 2,
                  color: isPassed ? primary : borderColor,
                ),
              );
            }
            final stepIndex = index ~/ 2;
            final isDone = stepIndex < currentStep || (currentStep == 3 && stepIndex == 3);
            final isCurrent = stepIndex == currentStep && currentStep < 3;

            return Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: (isDone || isCurrent) ? primary : (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle),
                shape: BoxShape.circle,
                border: Border.all(color: (isDone || isCurrent) ? primary : borderColor, width: 1.5),
                boxShadow: isCurrent ? [BoxShadow(color: primary.withValues(alpha: 0.35), blurRadius: 4, spreadRadius: 1)] : null,
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 8, color: Colors.white)
                  : (isCurrent ? Center(child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))) : null),
            );
          }),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(steps.length, (i) {
            final isActive = i <= currentStep;
            return SizedBox(
              width: 55,
              child: Text(
                steps[i],
                textAlign: i == 0 ? TextAlign.left : (i == steps.length - 1 ? TextAlign.right : TextAlign.center),
                style: AppTypography.labelSmall.copyWith(fontSize: 10, fontWeight: FontWeight.w500, color: isActive ? textPri : textSec),
              ),
            );
          }),
        ),
      ],
    );
  }

  int _getStep(String norm) {
    if (norm == 'DELIVERED') return 3;
    if (norm == 'SHIPPED' || norm == 'DISPATCHED' || norm == 'OUT_FOR_DELIVERY') return 2;
    if (norm == 'PROCESSING' || norm == 'PREPARING' || norm == 'CONFIRMED') return 1;
    return 0;
  }
}
