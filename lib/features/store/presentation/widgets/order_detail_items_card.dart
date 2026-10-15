import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../data/models/store_order_model.dart';
import '../../domain/entities/store_order_entity.dart';

class OrderDetailItemsCard extends StatelessWidget {
  final List<StoreOrderItemEntity> items;
  const OrderDetailItemsCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Items Ordered', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textPri)),
              Text('${items.length} ${items.length == 1 ? 'item' : 'items'}', style: TextStyle(fontSize: 13, color: textSec)),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Order items are being prepared.', style: TextStyle(fontSize: 13, color: textSec)))
          else
            ...List.generate(items.length, (index) {
              final item = items[index];
              final cleanName = StoreOrderItemModel.formatProductDisplayName(item.productName);
              final cleanVariant = StoreOrderItemModel.formatVariantDisplay(item.variantName);
              return Column(
                children: [
                  if (index > 0) Divider(color: borderColor, height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 52, height: 52,
                          color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle,
                          child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                              ? CachedNetworkImage(imageUrl: item.imageUrl!, fit: BoxFit.cover, httpHeaders: MediaUrlUtils.authHeaders, errorWidget: (context, url, dynamic error) => const Icon(Icons.shopping_bag_outlined, size: 24))
                              : const Icon(Icons.shopping_bag_outlined, size: 24),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cleanName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPri), maxLines: 2, overflow: TextOverflow.ellipsis),
                            if (cleanVariant != null && cleanVariant.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle, borderRadius: BorderRadius.circular(6)),
                                child: Text(cleanVariant, style: TextStyle(fontSize: 11, color: textSec)),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text('Qty: ${item.quantity}', style: TextStyle(fontSize: 12, color: textSec)),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: (item.returnStatus != null
                                                ? AppColor.warning
                                                : (item.isReturnable ? Colors.teal : Colors.orange))
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.returnStatus != null
                                            ? 'Return Requested'
                                            : (item.isReturnable ? 'Returnable' : 'Non-Returnable'),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: item.returnStatus != null
                                              ? AppColor.warning
                                              : (item.isReturnable ? Colors.teal : Colors.orange),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Image.asset('assets/images/coin.png', width: 14, height: 14),
                                    const SizedBox(width: 4),
                                    Text('${item.totalCoins} Coins', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPri)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}
