import 'package:flutter/material.dart';
import '../../../../core/services/in_app_review_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/common_reward_sheet.dart';

/// Referral specific wrapper for [CommonRewardSheet].
/// When [isPending] is true, coins and impact are NOT awarded/displayed,
/// and an informative pending status notice is shown until approval / conversion to business.
class ReferralSuccessSheet extends StatelessWidget {
  final int? coinsEarned;
  final int? impactEarned;
  final bool isPending;
  final VoidCallback onDone;
  final VoidCallback onAddAnother;

  const ReferralSuccessSheet({
    super.key,
    this.coinsEarned,
    this.impactEarned,
    this.isPending = false,
    required this.onDone,
    required this.onAddAnother,
  });

  static Future<void> show(
    BuildContext context, {
    int? coinsEarned,
    int? impactEarned,
    bool isPending = false,
    required VoidCallback onDone,
    required VoidCallback onAddAnother,
  }) {
    return CommonRewardSheet.show(
      context,
      title: 'Referral Shared Successfully!',
      subtitle: 'Sharing business leads empowers fellow peers to grow.',
      coinsEarned: isPending ? null : coinsEarned,
      impactEarned: isPending ? null : impactEarned,
      showCoins: isPending ? false : null,
      showImpact: isPending ? false : null,
      extraContent: isPending ? _buildPendingStatusNotice() : null,
      primaryButtonText: 'Back to Referrals',
      secondaryButtonText: 'Give Another Referral',
      onPrimaryTap: () {
        onDone();
        InAppReviewService.requestReview();
      },
      onSecondaryTap: onAddAnother,
      showSkyline: true,
    );
  }

  static Widget _buildPendingStatusNotice() {
    return Container(
      margin: const EdgeInsets.only(top: 2, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top_rounded,
              size: 16,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Status: Pending Approval',
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Life impact & coin rewards will be credited once this referral is converted to business.',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonRewardSheet(
      title: 'Referral Shared Successfully!',
      subtitle: 'Sharing business leads empowers fellow peers to grow.',
      coinsEarned: isPending ? null : coinsEarned,
      impactEarned: isPending ? null : impactEarned,
      showCoins: isPending ? false : null,
      showImpact: isPending ? false : null,
      extraContent: isPending ? _buildPendingStatusNotice() : null,
      primaryButtonText: 'Back to Referrals',
      secondaryButtonText: 'Give Another Referral',
      onPrimaryTap: onDone,
      onSecondaryTap: onAddAnother,
      showSkyline: true,
    );
  }
}
