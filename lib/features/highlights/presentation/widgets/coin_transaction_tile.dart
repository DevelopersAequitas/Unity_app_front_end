import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../../domain/entities/coin_wallet_entity.dart';

class CoinTransactionTile extends StatelessWidget {
  final CoinTransactionEntity transaction;

  const CoinTransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEarned = transaction.type == 'earned';

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.6,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isEarned
                  ? AppColor.success.withValues(alpha: 0.1)
                  : AppColor.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Center(
              child: Icon(
                isEarned ? Icons.add_circle_outline_rounded : Icons.remove_circle_outline_rounded,
                size: 16,
                color: isEarned ? AppColor.success : AppColor.error,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  transaction.title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (transaction.description.isNotEmpty) ...[
                  const SizedBox(height: 1.5),
                  Text(
                    transaction.description,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (transaction.date.isNotEmpty) ...[
                  const SizedBox(height: 1.5),
                  Text(
                    AppDateFormatter.format(transaction.date),
                    style: TextStyle(
                      fontSize: 9.5,
                      color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isEarned ? '+' : '-'}${transaction.amount}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isEarned ? const Color(0xFF059669) : AppColor.error,
            ),
          ),
        ],
      ),
    );
  }
}
