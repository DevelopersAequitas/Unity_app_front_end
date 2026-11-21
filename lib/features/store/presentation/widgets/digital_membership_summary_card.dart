import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_membership_entity.dart';
import 'checkout_terms_agreement_row.dart';

class DigitalMembershipSummaryCard extends StatefulWidget {
  final StoreMembershipPlanEntity? plan;
  final StoreMembershipQuoteEntity? quote;
  final int walletBalance;
  final bool isRenewing;
  final VoidCallback onConfirm;

  const DigitalMembershipSummaryCard({
    super.key,
    required this.plan,
    required this.quote,
    required this.walletBalance,
    required this.isRenewing,
    required this.onConfirm,
  });

  @override
  State<DigitalMembershipSummaryCard> createState() =>
      _DigitalMembershipSummaryCardState();
}

class _DigitalMembershipSummaryCardState
    extends State<DigitalMembershipSummaryCard> {
  void _onPay(bool canPay, int price, int shortfall) {
    if (widget.isRenewing) return;
    if (!canPay) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColor.error,
          content: Text(
            'Insufficient balance: $price Coins required ($shortfall needed).',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
      return;
    }
    widget.onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final p = widget.plan;
    final price = (p != null && p.priceCoins > 0)
        ? p.priceCoins
        : (widget.quote?.priceCoins ?? 0);
    final canPay = widget.walletBalance >= price && price > 0;
    final shortfall = widget.walletBalance < price
        ? price - widget.walletBalance
        : 0;
    final dur = (p?.durationMonths == 12)
        ? '1 Year'
        : '${p?.durationMonths ?? 1} ${(p?.durationMonths ?? 1) == 1 ? "Month" : "Months"}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Digital Order Summary',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: textPri,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          _row('Plan Duration', dur, textSec, textPri),
          const SizedBox(height: 6),
          _row(
            'Digital Delivery',
            'Free Instant Activation (0 Coins)',
            textSec,
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 6),
          _row(
            'Wallet Balance',
            '${widget.walletBalance} Coins',
            textSec,
            textPri,
          ),
          const SizedBox(height: 6),
          Divider(color: borderColor, height: 1),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Coins to Debit',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textPri,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/coin.png', width: 16, height: 16),
                  const SizedBox(width: 5),
                  Text(
                    '$price',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'Coins',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSec,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const CheckoutTermsAgreementRow(),
          const SizedBox(height: 14),
          Container(
            height: 48,
            decoration: BoxDecoration(
              gradient: canPay ? AppColor.brandGradient : null,
              color: canPay
                  ? null
                  : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
              borderRadius: BorderRadius.circular(14),
              boxShadow: canPay
                  ? [
                      BoxShadow(
                        color: AppColor.primaryPink.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: ElevatedButton(
              onPressed: () => _onPay(canPay, price, shortfall),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: widget.isRenewing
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
                          ? 'Confirm & Extend Membership'
                          : 'Insufficient Coins ($shortfall needed)',
                      style: TextStyle(
                        fontSize: 13.5,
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

  Widget _row(String label, String value, Color labelColor, Color valueColor) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: labelColor),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      );
}
