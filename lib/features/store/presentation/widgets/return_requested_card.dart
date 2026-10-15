import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class ReturnRequestedCard extends StatelessWidget {
  final String? status;
  final String? returnNumber;
  final String? productName;
  final int? refundCoins;

  const ReturnRequestedCard({
    super.key,
    this.status,
    this.returnNumber,
    this.productName,
    this.refundCoins,
  });

  (Color, String, String, String, IconData) _config(String? raw) {
    final s = (raw ?? 'REQUESTED').toUpperCase().replaceAll('-', '_');
    if (s.contains('APPROV') || s.contains('ACCEPT')) {
      return (AppColor.success, 'ACCEPTED', 'Return Request Accepted', 'Return approved. Courier pickup scheduled.', Icons.check_circle_outline_rounded);
    }
    if (s.contains('RECEIV') || s.contains('INSPECT')) {
      return (AppColor.primaryBlue, 'ITEM RECEIVED', 'Item Received at Hub', 'Quality inspection in progress before refund.', Icons.inventory_2_outlined);
    }
    if (s.contains('REFUND') || s.contains('COMPLET')) {
      return (AppColor.success, 'REFUNDED', 'Return Completed & Refunded', 'Coins refunded to your Unity wallet.', Icons.paid_outlined);
    }
    if (s.contains('REJECT') || s.contains('DECLIN')) {
      return (AppColor.error, 'REJECTED', 'Return Request Declined', 'Item did not meet return policy.', Icons.cancel_outlined);
    }
    return (AppColor.warning, 'IN REVIEW', 'Return Request Under Review', 'Spent coins will be refunded once inspection is approved.', Icons.assignment_turned_in_outlined);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final (badgeColor, badgeText, title, note, icon) = _config(status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: badgeColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: textPri)),
                    const SizedBox(height: 2),
                    Text(
                      returnNumber != null ? 'Ref: $returnNumber' : 'Request status update',
                      style: TextStyle(fontSize: 11.5, color: textSec, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(badgeText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: badgeColor, letterSpacing: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColor.darkBackground : AppColor.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/coin.png', width: 16, height: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        refundCoins != null && refundCoins! > 0
                            ? '$refundCoins Coins will be refunded upon inspection approval.'
                            : note,
                        style: TextStyle(fontSize: 11, color: textSec, fontWeight: FontWeight.w400, height: 1.3),
                      ),
                    ),
                  ],
                ),
                if (productName != null && productName!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Item: $productName',
                    style: TextStyle(fontSize: 10.5, color: textSec.withValues(alpha: 0.8), fontWeight: FontWeight.w400),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
