import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_quote_entity.dart';
import 'checkout_terms_agreement_row.dart';
import 'insufficient_coins_dialog.dart';

class CheckoutQuoteSummary extends StatefulWidget {
  final StoreQuoteEntity quote;
  final VoidCallback onConfirm;
  final bool isPlacing;

  const CheckoutQuoteSummary({
    super.key,
    required this.quote,
    required this.onConfirm,
    this.isPlacing = false,
  });

  @override
  State<CheckoutQuoteSummary> createState() => _CheckoutQuoteSummaryState();
}

class _CheckoutQuoteSummaryState extends State<CheckoutQuoteSummary> {
  void _handlePay(bool canPay, StoreQuoteEntity q) {
    if (!canPay) {
      if (q.coinShortfall > 0)
        InsufficientCoinsDialog.show(
          context,
          message: 'You have a shortfall of ${q.coinShortfall} Coins.',
          shortfall: q.coinShortfall,
        );
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final q = widget.quote;
    final canPay = q.canProceed && q.coinShortfall == 0;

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
          Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textPri,
            ),
          ),
          const SizedBox(height: 12),
          _row('Items Total', '${q.subtotalCoins}', textSec, textPri),
          const SizedBox(height: 8),
          _row(
            'Delivery Charges',
            q.deliveryChargeCoins == 0 ? 'FREE' : '${q.deliveryChargeCoins}',
            textSec,
            q.deliveryChargeCoins == 0 ? AppColor.success : textPri,
          ),
          const Divider(height: 20),
          _row(
            'Total Payable',
            '${q.totalCoinsPayable}',
            textPri,
            const Color(0xFFD97706),
            isTotal: true,
          ),
          if (q.bonusCoinsToDebit > 0 || q.earnedCoinsToDebit > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Coin Split: ${q.bonusCoinsToDebit} Bonus + ${q.earnedCoinsToDebit} Earned Coins',
                style: TextStyle(fontSize: 11, color: textSec),
              ),
            ),
          if (q.coinShortfall > 0)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: InkWell(
                onTap: () => InsufficientCoinsDialog.show(
                  context,
                  message:
                      'You have a shortfall of ${q.coinShortfall} Coins in your wallet.',
                  shortfall: q.coinShortfall,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColor.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Shortfall of ${q.coinShortfall} Coins. Tap for details.',
                          style: const TextStyle(
                            color: AppColor.error,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          const CheckoutTermsAgreementRow(),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: canPay ? AppColor.brandGradient : null,
              color: canPay
                  ? null
                  : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
              borderRadius: BorderRadius.circular(24),
              boxShadow: canPay
                  ? [
                      BoxShadow(
                        color: AppColor.primaryPink.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: ElevatedButton(
              onPressed: () => _handlePay(canPay, q),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: widget.isPlacing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      canPay
                          ? 'Confirm & Pay with Coins'
                          : 'Insufficient Coins (${q.coinShortfall} needed)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: canPay ? Colors.white : textSec,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value,
    Color labelColor,
    Color valueColor, {
    bool isTotal = false,
  }) {
    final showCoin = value != 'FREE';
    final sz = isTotal ? 16.0 : 13.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isTotal ? 14 : 12.5,
              fontWeight: isTotal ? FontWeight.w500 : FontWeight.w400,
              color: labelColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showCoin) ...[
              Image.asset('assets/images/coin.png', width: sz, height: sz),
              const SizedBox(width: 4),
            ],
            Text(
              value,
              style: TextStyle(
                fontSize: isTotal ? 16 : 13,
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
