import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_cart_entity.dart';

class CartItemTile extends StatelessWidget {
  final StoreCartItemEntity item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final totalCoins = item.totalCoins > 0
        ? item.totalCoins
        : (item.unitCoinPrice * item.quantity);
    final limitLabel = item.minPurchaseQuantity > 1
        ? ' • Min ${item.minPurchaseQuantity}'
        : (item.maxPurchaseQuantity != null
              ? ' • Max ${item.maxPurchaseQuantity}'
              : '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isMembership
              ? AppColor.primaryPink.withValues(alpha: 0.35)
              : border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: item.isMembership ? AppColor.brandGradient : null,
                color: item.isMembership
                    ? null
                    : (isDark
                          ? AppColor.darkSurfaceSubtle
                          : AppColor.lightSurfaceSubtle),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: border),
              ),
              child: item.isMembership
                  ? const Icon(
                      Icons.workspace_premium_rounded,
                      size: 32,
                      color: Colors.white,
                    )
                  : (item.imageUrl != null && item.imageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: item.imageUrl!,
                            fit: BoxFit.cover,
                            httpHeaders:
                                (item.imageUrl!.contains('/api/v1/files/') ||
                                    item.imageUrl!.contains('/api/files/'))
                                ? MediaUrlUtils.authHeaders
                                : null,
                            errorWidget: (_, u, e) => Padding(
                              padding: const EdgeInsets.all(8),
                              child: SvgPicture.asset(
                                'assets/icons-svg/peers_store_2d.svg',
                                fit: BoxFit.contain,
                                placeholderBuilder: (_) => Image.asset(
                                  'assets/logo/peers_global_logo.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(8),
                            child: SvgPicture.asset(
                              'assets/icons-svg/peers_store_2d.svg',
                              fit: BoxFit.contain,
                              placeholderBuilder: (_) => Image.asset(
                                'assets/logo/peers_global_logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          )),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                          color: textPri,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: textSec,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: (item.isMembership ? AppColor.primaryPink : textSec)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.isMembership
                        ? 'Digital VIP Plan • Extends Validity'
                        : '${item.variantName ?? 'Standard'}$limitLabel',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: item.isMembership ? AppColor.primaryPink : textSec,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/coin.png',
                            width: 14,
                            height: 14,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '$totalCoins Coins',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    item.isMembership
                        ? _buildDigitalBadge()
                        : _buildStepper(textSec),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalBadge() => Container(
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 9),
    decoration: BoxDecoration(
      color: AppColor.primaryBlue.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColor.primaryBlue.withValues(alpha: 0.28)),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bolt_rounded, size: 13, color: AppColor.primaryBlue),
        SizedBox(width: 3),
        Text(
          'Extension',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColor.primaryBlue,
          ),
        ),
      ],
    ),
  );

  Widget _buildStepper(Color secColor) {
    const accent = AppColor.primaryPink;
    final minQ = item.minPurchaseQuantity > 0 ? item.minPurchaseQuantity : 1;
    final maxQ = item.maxPurchaseQuantity != null
        ? item.maxPurchaseQuantity!.clamp(1, item.availableStock)
        : item.availableStock;
    final canDec = item.quantity > minQ;
    final canInc = item.quantity < maxQ;
    final decTap = canDec
        ? () {
            HapticFeedback.lightImpact();
            onQuantityChanged(item.quantity - 1);
          }
        : (minQ == 1 ? onRemove : null);
    final incTap = canInc
        ? () {
            HapticFeedback.lightImpact();
            onQuantityChanged(item.quantity + 1);
          }
        : null;

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: decTap,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                canDec
                    ? Icons.remove_rounded
                    : (minQ == 1 ? Icons.close_rounded : Icons.remove_rounded),
                size: 14,
                color: decTap != null
                    ? accent
                    : secColor.withValues(alpha: 0.35),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${item.quantity}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: accent,
              ),
            ),
          ),
          InkWell(
            onTap: incTap,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.add_rounded,
                size: 14,
                color: incTap != null
                    ? accent
                    : secColor.withValues(alpha: 0.35),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
