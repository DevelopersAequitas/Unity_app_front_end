import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../data/models/store_order_model.dart';
import '../../domain/entities/store_order_entity.dart';

class ReturnItemSelectorSection extends StatelessWidget {
  final List<StoreOrderItemEntity> items;
  final String? selectedItemId;
  final ValueChanged<String> onItemSelected;

  const ReturnItemSelectorSection({
    super.key,
    required this.items,
    required this.selectedItemId,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Item to Return', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: textPri)),
        const SizedBox(height: 8),
        ...items.map((item) {
          final isSelected = item.id == selectedItemId;
          final isReturnable = item.isReturnable;
          final isAlreadyReturned = item.returnStatus != null && item.returnStatus!.isNotEmpty;
          final isEligible = isReturnable && !isAlreadyReturned;
          final cleanName = StoreOrderItemModel.formatProductDisplayName(item.productName);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: isEligible ? 1.0 : 0.55,
              child: InkWell(
                onTap: isEligible ? () => onItemSelected(item.id) : null,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColor.primaryPink.withValues(alpha: 0.08) : (isDark ? AppColor.darkBackground : AppColor.lightSurfaceSubtle),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSelected ? AppColor.primaryPink : (isDark ? AppColor.darkBorder : AppColor.lightBorder), width: isSelected ? 1.5 : 1.0),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : (isReturnable ? Icons.radio_button_unchecked : Icons.do_not_disturb_on_outlined),
                        size: 18,
                        color: isSelected ? AppColor.primaryPink : textSec,
                      ),
                      const SizedBox(width: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 36,
                          height: 36,
                          color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle,
                          child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: item.imageUrl!,
                                  fit: BoxFit.cover,
                                  httpHeaders: MediaUrlUtils.authHeaders,
                                  errorWidget: (context, url, dynamic error) => const Icon(Icons.shopping_bag_outlined, size: 18),
                                )
                              : const Icon(Icons.shopping_bag_outlined, size: 18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cleanName,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textPri),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isAlreadyReturned
                                  ? 'Return Already Requested'
                                  : (isReturnable ? 'Eligible for return (Qty: ${item.quantity})' : 'Non-Returnable product'),
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isAlreadyReturned
                                    ? AppColor.warning
                                    : (isReturnable ? Colors.teal : Colors.orange),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
