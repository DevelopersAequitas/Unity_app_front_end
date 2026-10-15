import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_order_entity.dart';

class OrderDetailPricingCard extends StatelessWidget {
  final StoreOrderEntity order;

  const OrderDetailPricingCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final subtotal = order.subtotalCoins > 0 ? order.subtotalCoins : order.totalCoinsPaid;
    final hasDebitedSplit = order.earnedCoinsDebited > 0 || order.bonusCoinsDebited > 0;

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
          Text('Coin Payment Summary', style: AppTypography.titleMedium.copyWith(color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary)),
          const SizedBox(height: 12),
          _row('Items Subtotal', '$subtotal Coins', textSec),
          const SizedBox(height: 8),
          _feeRow('Delivery Fee', order.deliveryChargeCoins, textSec),
          if (order.discountCoins > 0) ...[
            const SizedBox(height: 8),
            _row('Discount', '-${order.discountCoins} Coins', AppColor.success),
          ],
          Divider(color: borderColor, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Coins Paid', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w500, color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary)),
              Row(
                children: [
                  Image.asset('assets/images/coin.png', width: 16, height: 16),
                  const SizedBox(width: 6),
                  Text('${order.totalCoinsPaid} Coins', style: AppTypography.titleMedium.copyWith(color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary)),
                ],
              ),
            ],
          ),
          if (hasDebitedSplit) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: (isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Bonus Debited: ${order.bonusCoinsDebited}', style: AppTypography.bodySmall.copyWith(color: textSec)),
                  Text('Earned Debited: ${order.earnedCoinsDebited}', style: AppTypography.bodySmall.copyWith(color: textSec)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: color)),
        Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }

  Widget _feeRow(String label, int fee, Color textSec) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: textSec)),
        fee == 0
            ? Text('FREE', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500, color: AppColor.success))
            : Text('$fee Coins', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500, color: textSec)),
      ],
    );
  }
}
