import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import 'earn_coins_actions_view.dart';

class InsufficientCoinsDialog extends StatelessWidget {
  final String message;
  final int? shortfall;
  final VoidCallback? onAdjustCart;

  const InsufficientCoinsDialog({
    super.key,
    required this.message,
    this.shortfall,
    this.onAdjustCart,
  });

  static Future<void> show(
    BuildContext context, {
    required String message,
    int? shortfall,
    VoidCallback? onAdjustCart,
  }) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => InsufficientCoinsDialog(
      message: message,
      shortfall: shortfall,
      onAdjustCart: onAdjustCart,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final isMinOrder = message.toLowerCase().contains('worth at least') || message.toLowerCase().contains('minimum order');
    final isMinBalance = !isMinOrder && (message.toLowerCase().contains('minimum balance') || message.toLowerCase().contains('minimum of'));
    final title = isMinOrder ? 'Minimum Order Required' : (isMinBalance ? 'Minimum Balance Required' : 'Insufficient Coin Balance');
    final bannerText = isMinOrder
        ? 'Please add more products to your cart to meet the minimum order requirement.'
        : (isMinBalance
            ? 'You must maintain the required minimum balance in your wallet to purchase products from Peers Store.'
            : 'You need more Unity Coins to complete this purchase. Earn coins below or adjust your cart.');

    return Container(
      decoration: BoxDecoration(color: surfaceColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 12,
        bottom: math.max(
          MediaQuery.of(context).viewInsets.bottom,
          math.max(
            MediaQuery.viewPaddingOf(context).bottom,
            MediaQuery.paddingOf(context).bottom,
          ),
        ) + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: const Color(0xFFF59E0B).withValues(alpha: 0.14), shape: BoxShape.circle),
                child: Center(child: Image.asset('assets/images/coin.png', width: 28, height: 28)),
              ),
              const SizedBox(height: 12),
              Text(title, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPri), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(message, style: AppTypography.bodySmall.copyWith(color: textSec, fontSize: 12.5, height: 1.35), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColor.error.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColor.error.withValues(alpha: 0.2))),
                child: Row(
                  children: [
                    Icon(isMinOrder ? Icons.add_shopping_cart_rounded : (isMinBalance ? Icons.account_balance_wallet_outlined : Icons.info_outline_rounded), size: 16, color: AppColor.error),
                    const SizedBox(width: 8),
                    Expanded(child: Text(bannerText, style: TextStyle(fontSize: 11, color: textPri, height: 1.3))),
                  ],
                ),
              ),
              if (!isMinOrder) ...[
                const SizedBox(height: 14),
                const EarnCoinsActionsView(),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), side: BorderSide(color: borderColor), padding: const EdgeInsets.symmetric(vertical: 10)),
                      child: Text('Close', style: TextStyle(color: textPri, fontWeight: FontWeight.w500, fontSize: 13)),
                    ),
                  ),
                  if (isMinOrder || onAdjustCart != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          if (onAdjustCart != null) { onAdjustCart!(); }
                          else { Navigator.of(context).popUntil((r) => r.settings.name == AppRoutes.storeHome || r.isFirst); }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 10)),
                        child: Text(isMinOrder ? 'Add Products' : 'Adjust Cart', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12.5)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
  }
}
