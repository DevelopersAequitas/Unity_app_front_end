import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../../domain/entities/store_order_entity.dart';
import 'order_status_badge.dart';

class OrderDetailHeaderCard extends StatelessWidget {
  final StoreOrderEntity order;

  const OrderDetailHeaderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    final dateStr = order.createdAt != null
        ? AppDateFormatter.formatDateTime(order.createdAt)
        : 'Recently Placed';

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Order #${order.orderNumber}',
                  style: AppTypography.titleMedium.copyWith(color: textPri),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: textSec,
                tooltip: 'Copy Order ID',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: order.orderNumber));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order ID copied to clipboard'), duration: Duration(seconds: 2)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.access_time_rounded, size: 14, color: textSec),
              const SizedBox(width: 4),
              Text(dateStr, style: AppTypography.bodySmall.copyWith(color: textSec)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OrderStatusBadge(status: order.displayStatus),
              _buildBadge(textSec, order.deliveryType.replaceAll('_', ' ')),
              _buildBadge(AppColor.success, 'PAID WITH COINS'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(fontSize: 10.5, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }
}
