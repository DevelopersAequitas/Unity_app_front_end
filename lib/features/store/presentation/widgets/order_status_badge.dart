import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';

class OrderStatusBadge extends StatelessWidget {
  final String status;
  final bool isCompact;
  final bool showIcon;

  const OrderStatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final config = _resolveConfig(context);
    final iconSize = isCompact ? 10.5 : 12.0;
    final boxSize = isCompact ? 17.0 : 20.0;

    return Container(
      padding: EdgeInsets.fromLTRB(isCompact ? 4.5 : 5.5, isCompact ? 3.0 : 4.0, isCompact ? 8.5 : 10.5, isCompact ? 3.0 : 4.0),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: isDark ? 0.13 : 0.08),
        borderRadius: BorderRadius.circular(isCompact ? 7.5 : 8.5),
        border: Border.all(color: config.color.withValues(alpha: isDark ? 0.32 : 0.22), width: 0.95),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: boxSize,
            height: boxSize,
            decoration: BoxDecoration(
              color: config.color.withValues(alpha: isDark ? 0.22 : 0.14),
              borderRadius: BorderRadius.circular(isCompact ? 4.5 : 5.5),
            ),
            child: Center(
              child: Icon(config.icon, size: iconSize, color: config.color),
            ),
          ),
          SizedBox(width: isCompact ? 5.5 : 7.0),
          Text(
            config.label,
            style: AppTypography.labelSmall.copyWith(
              fontSize: isCompact ? 10.5 : 11.5,
              fontWeight: FontWeight.w500,
              color: config.color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _resolveConfig(BuildContext context) {
    final norm = status.trim().toUpperCase().replaceAll('-', '_');
    final primary = Theme.of(context).colorScheme.primary;

    switch (norm) {
      case 'DELIVERED':
        return const _StatusConfig('Delivered', Icons.verified_rounded, Color(0xFF059669));
      case 'CANCELLED':
        return const _StatusConfig('Cancelled', Icons.cancel_rounded, Color(0xFFDC2626));
      case 'OUT_FOR_DELIVERY':
        return const _StatusConfig('Out for Delivery', Icons.delivery_dining_rounded, Color(0xFF0284C7));
      case 'SHIPPED':
      case 'DISPATCHED':
        return const _StatusConfig('Shipped', Icons.local_shipping_rounded, Color(0xFF2563EB));
      case 'PROCESSING':
      case 'PREPARING':
        return const _StatusConfig('Processing', Icons.inventory_2_rounded, Color(0xFFD97706));
      case 'CONFIRMED':
        return _StatusConfig('Confirmed', Icons.task_alt_rounded, primary);
      case 'PLACED':
      case 'ORDER_PLACED':
      case 'PENDING':
        return _StatusConfig('Order Placed', Icons.receipt_long_rounded, primary);
      case 'REFUNDED':
      case 'RETURN_COMPLETED':
      case 'RETURN_REFUNDED':
        return const _StatusConfig('Refunded', Icons.currency_exchange_rounded, Color(0xFF059669));
      case 'RETURN_REQUESTED':
      case 'RETURN_PENDING':
      case 'RETURN_INITIATED':
        return const _StatusConfig('Return Requested', Icons.replay_rounded, Color(0xFF7C3AED));
      case 'RETURN_APPROVED':
      case 'RETURN_ACCEPTED':
        return const _StatusConfig('Return Approved', Icons.task_alt_rounded, Color(0xFF059669));
      case 'RETURN_REJECTED':
      case 'RETURN_DECLINED':
      case 'REJECTED':
        return const _StatusConfig('Return Declined', Icons.highlight_off_rounded, Color(0xFFDC2626));
      case 'RETURNED':
        return const _StatusConfig('Returned', Icons.replay_rounded, Color(0xFF7C3AED));
      case 'FAILED':
        return const _StatusConfig('Failed', Icons.error_outline_rounded, Color(0xFFDC2626));
      default:
        final words = norm.split('_').where((w) => w.isNotEmpty).map(
          (w) => '${w[0]}${w.substring(1).toLowerCase()}',
        );
        final title = words.join(' ');
        return _StatusConfig(title.isEmpty ? 'Pending' : title, Icons.info_outline_rounded, primary);
    }
  }
}

class _StatusConfig {
  final String label;
  final IconData icon;
  final Color color;

  const _StatusConfig(this.label, this.icon, this.color);
}
