import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../data/models/store_order_model.dart';
import '../../domain/entities/store_order_entity.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  final StoreOrderEntity order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final firstItemName = firstItem != null ? StoreOrderItemModel.formatProductDisplayName(firstItem.productName) : 'Merchandise Order';
    final isPickup = order.deliveryType.toUpperCase().contains('PICK');
    final deliveryLabel = isPickup ? 'Pickup' : 'Delivery';
    final dateStr = order.createdAt != null ? AppDateFormatter.format(order.createdAt) : 'Recent';
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OrderStatusBadge(status: order.displayStatus),
                    Text(dateStr, style: AppTypography.bodySmall.copyWith(fontSize: 11.5, color: textSec)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 48,
                        height: 48,
                        color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle,
                        child: firstItem?.imageUrl != null && firstItem!.imageUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: firstItem.imageUrl!,
                                fit: BoxFit.cover,
                                httpHeaders: MediaUrlUtils.authHeaders,
                                errorWidget: (context, url, dynamic error) => const Icon(Icons.shopping_bag_outlined, size: 22),
                              )
                            : const Icon(Icons.shopping_bag_outlined, size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(firstItemName, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 3),
                          Text('Order #${order.orderNumber}', style: AppTypography.bodySmall.copyWith(fontSize: 11, color: textSec)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/coin.png', width: 14, height: 14),
                        const SizedBox(width: 4),
                        Text('${order.totalCoinsPaid}', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
                      ],
                    ),
                  ],
                ),
                Divider(color: borderColor, height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${order.items.length} ${order.items.length == 1 ? "item" : "items"} • $deliveryLabel', style: AppTypography.bodySmall.copyWith(fontSize: 11.5, color: textSec)),
                    Row(
                      children: [
                        Text('View Details', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: primary)),
                        const SizedBox(width: 2),
                        Icon(Icons.arrow_forward_ios_rounded, size: 10, color: primary),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
