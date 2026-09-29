import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../../domain/entities/claim_coin_entity.dart';

class ClaimRequestStatusTile extends StatelessWidget {
  final ClaimCoinEntity claim;

  const ClaimRequestStatusTile({super.key, required this.claim});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusConfig = _getStatusConfig(claim.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  claim.activityLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusConfig.backgroundColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusConfig.icon, size: 10.5, color: statusConfig.textColor),
                    const SizedBox(width: 3.5),
                    Text(
                      statusConfig.label,
                      style: TextStyle(
                        color: statusConfig.textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Image.asset('assets/images/coin.png', width: 13, height: 13),
              const SizedBox(width: 4),
              Text(
                '+${claim.coinsAwarded > 0 ? claim.coinsAwarded : '—'} Coins',
                style: const TextStyle(
                  color: Color(0xFFD97706),
                  fontWeight: FontWeight.w600,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          if (claim.subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              claim.subtitle,
              style: TextStyle(
                color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                fontSize: 11,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (claim.reviewNote != null && claim.reviewNote!.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              'Remarks: ${claim.reviewNote}',
              style: TextStyle(
                color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                fontStyle: FontStyle.italic,
                fontSize: 10,
              ),
            ),
          ],
          if (claim.createdAt.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              AppDateFormatter.formatDateTime(claim.createdAt),
              style: TextStyle(
                color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                fontSize: 9.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  _ClaimStatusConfig _getStatusConfig(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const _ClaimStatusConfig(
          label: 'Approved',
          backgroundColor: Color(0x1F10B981),
          textColor: Color(0xFF059669),
          icon: Icons.check_circle_rounded,
        );
      case 'rejected':
        return const _ClaimStatusConfig(
          label: 'Rejected',
          backgroundColor: Color(0x1FEF4444),
          textColor: Color(0xFFDC2626),
          icon: Icons.cancel_rounded,
        );
      case 'pending':
      default:
        return const _ClaimStatusConfig(
          label: 'Pending Review',
          backgroundColor: Color(0x1FF59E0B),
          textColor: Color(0xFFD97706),
          icon: Icons.hourglass_top_rounded,
        );
    }
  }
}

class _ClaimStatusConfig {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;

  const _ClaimStatusConfig({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
  });
}
