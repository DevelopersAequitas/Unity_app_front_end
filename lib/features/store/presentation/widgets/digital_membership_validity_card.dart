import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_membership_entity.dart';

class DigitalMembershipValidityCard extends StatelessWidget {
  final StoreMembershipStatusEntity? currentStatus;
  final StoreMembershipPlanEntity? plan;
  final StoreMembershipQuoteEntity? quote;

  const DigitalMembershipValidityCard({
    super.key,
    required this.currentStatus,
    required this.plan,
    required this.quote,
  });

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

    final curEnd = (currentStatus?.endDate?.isNotEmpty == true)
        ? currentStatus!.endDate!
        : 'No Active Plan';
    final months = plan?.durationMonths ?? 1;
    final durLabel = months == 12
        ? '1 Year'
        : '$months ${months == 1 ? "Month" : "Months"}';
    final isQuoteMatching =
        quote != null &&
        (quote!.planId == plan?.id || quote!.durationMonths == months);
    final newEnd = (isQuoteMatching && quote!.newEndDate.isNotEmpty)
        ? quote!.newEndDate
        : _calculateDynamicEndDate(currentStatus?.endDate, months);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.primaryPink.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryPink.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan?.name.isNotEmpty == true
                          ? plan!.name
                          : '$durLabel VIP Membership',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: textPri,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Account Upgrade • $durLabel Instant Extension',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: textSec,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _dateColumn(
                    'Current Validity',
                    curEnd,
                    textSec,
                    textPri,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColor.primaryPink.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: AppColor.primaryPink,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _dateColumn(
                    'New Validity',
                    newEnd,
                    textSec,
                    const Color(0xFF10B981),
                    isExtended: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _perkRow(
            'Unlimited Peer Directory & Business Introductions',
            textPri,
          ),
          const SizedBox(height: 4),
          _perkRow(
            'Zero delivery fees on all Unity Store merchandise',
            textPri,
          ),
        ],
      ),
    );
  }

  Widget _dateColumn(
    String label,
    String value,
    Color labelColor,
    Color valueColor, {
    bool isExtended = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: labelColor),
            ),
          ),
          if (isExtended) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '+Extends',
                style: TextStyle(
                  fontSize: 9,
                  color: Color(0xFF10B981),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 3),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: valueColor,
        ),
      ),
    ],
  );

  Widget _perkRow(String title, Color textColor) => Row(
    children: [
      const Icon(
        Icons.check_circle_rounded,
        size: 13,
        color: Color(0xFF10B981),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11.5,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );

  String _calculateDynamicEndDate(
    String? currentEndDateStr,
    int durationMonths,
  ) {
    DateTime baseDate = DateTime.now();
    if (currentEndDateStr != null && currentEndDateStr.isNotEmpty) {
      final parsed = DateTime.tryParse(currentEndDateStr);
      if (parsed != null && parsed.isAfter(baseDate)) {
        baseDate = parsed;
      }
    }
    final targetDate = DateTime(
      baseDate.year,
      baseDate.month + durationMonths,
      baseDate.day,
    );
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${targetDate.day.toString().padLeft(2, '0')} ${m[targetDate.month - 1]} ${targetDate.year}';
  }
}
