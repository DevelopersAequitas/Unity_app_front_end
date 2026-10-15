import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';

class ProductQuantitySelector extends StatelessWidget {
  final int quantity;
  final int minQuantity;
  final int? maxQuantity;
  final int availableStock;
  final ValueChanged<int> onChanged;

  const ProductQuantitySelector({
    super.key,
    required this.quantity,
    this.minQuantity = 1,
    this.maxQuantity,
    required this.availableStock,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    const accent = AppColor.primaryPink;

    final minQ = minQuantity > 0 ? minQuantity : 1;
    final maxQ = maxQuantity != null ? maxQuantity!.clamp(1, availableStock) : availableStock;
    final canDec = quantity > minQ;
    final canInc = quantity < maxQ;
    final hasLimits = minQuantity > 1 || maxQuantity != null;

    final limitText = [
      if (minQuantity > 1) 'Min $minQuantity',
      if (maxQuantity != null) 'Max $maxQuantity',
    ].join(' • ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Select Quantity', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: textPri)),
                if (hasLimits) ...[
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 12, color: Color(0xFFD97706)),
                        const SizedBox(width: 4),
                        Text('$limitText units', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFFD97706))),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: canDec ? () { HapticFeedback.lightImpact(); onChanged(quantity - 1); } : null,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(19)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    child: Icon(Icons.remove_rounded, size: 16, color: canDec ? accent : textSec.withValues(alpha: 0.3)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text('$quantity', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: accent)),
                ),
                InkWell(
                  onTap: canInc ? () { HapticFeedback.lightImpact(); onChanged(quantity + 1); } : null,
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(19)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    child: Icon(Icons.add_rounded, size: 16, color: canInc ? accent : textSec.withValues(alpha: 0.3)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
