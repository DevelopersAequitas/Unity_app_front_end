import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_color.dart';

/// Gamified Cart Coin Progress Bar (Blinkit / Zepto style).
/// Displays live milestone progress for Minimum Order Value (required to checkout)
/// and Free Delivery Thresholds with smooth animation and actionable add-on cues.
class CartCoinProgressBar extends StatelessWidget {
  final int subtotalCoins;
  final int minOrderCoins;
  final int freeDeliveryCoins;
  final int userCoins;
  final int minWalletCoinsRequired;
  final VoidCallback? onBrowseMore;

  const CartCoinProgressBar({
    super.key,
    required this.subtotalCoins,
    required this.minOrderCoins,
    this.freeDeliveryCoins = 0,
    required this.userCoins,
    this.minWalletCoinsRequired = 0,
    this.onBrowseMore,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    // Determine the active milestone target
    // 1. First priority: Minimum Order required to checkout
    final bool hasMinOrder = minOrderCoins > 0;
    final bool isUnderMinOrder = hasMinOrder && subtotalCoins < minOrderCoins;

    // 2. Second priority: Free Delivery threshold (if configured and min order is met)
    final bool hasFreeDelivery = freeDeliveryCoins > minOrderCoins;
    final bool isUnderFreeDelivery = hasFreeDelivery && subtotalCoins < freeDeliveryCoins;

    // Active target calculation
    final int targetCoins;
    final String milestoneTitle;
    final String promptText;
    final bool isGoalAchieved;

    if (isUnderMinOrder) {
      targetCoins = minOrderCoins;
      final remaining = minOrderCoins - subtotalCoins;
      milestoneTitle = 'Minimum Order Milestone';
      promptText = 'Add $remaining more Coins to unlock Checkout & Redeem';
      isGoalAchieved = false;
    } else if (hasFreeDelivery && isUnderFreeDelivery) {
      targetCoins = freeDeliveryCoins;
      final remaining = freeDeliveryCoins - subtotalCoins;
      milestoneTitle = 'Free Delivery Goal';
      promptText = 'Add $remaining more Coins to unlock Free Delivery!';
      isGoalAchieved = false;
    } else if (hasMinOrder || hasFreeDelivery) {
      targetCoins = hasFreeDelivery ? freeDeliveryCoins : minOrderCoins;
      milestoneTitle = hasFreeDelivery ? 'Free Delivery Unlocked! 🚚' : 'Minimum Order Reached! 🚀';
      promptText = hasFreeDelivery
          ? '🎉 Congratulations! You have unlocked FREE Delivery!'
          : '🎉 You are eligible to checkout & redeem with coins!';
      isGoalAchieved = true;
    } else {
      // Fallback if neither threshold is set
      targetCoins = userCoins > 0 ? userCoins : subtotalCoins;
      milestoneTitle = 'Cart Value';
      promptText = 'Your items are ready for checkout.';
      isGoalAchieved = true;
    }

    final double rawProgress = targetCoins > 0 ? (subtotalCoins / targetCoins) : 1.0;
    final double progress = rawProgress.clamp(0.0, 1.0);
    final int progressPercent = (progress * 100).round();

    // Check if user is below the minimum required wallet balance to purchase
    final bool isUnderMinBalance = minWalletCoinsRequired > 0 && userCoins < minWalletCoinsRequired;

    // Check if cart exceeds available wallet balance
    final bool isWalletShortfall = userCoins > 0 && subtotalCoins > userCoins;
    final int shortfall = isWalletShortfall ? subtotalCoins - userCoins : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isGoalAchieved
              ? const Color(0xFF10B981).withValues(alpha: 0.35)
              : (isUnderMinOrder ? const Color(0xFFF59E0B).withValues(alpha: 0.35) : borderColor),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isGoalAchieved
                ? const Color(0xFF10B981).withValues(alpha: isDark ? 0.12 : 0.06)
                : const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.10 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Row: Milestone Title + Target Coins Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isGoalAchieved
                            ? const Color(0xFF10B981).withValues(alpha: 0.15)
                            : const Color(0xFFF59E0B).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isGoalAchieved
                            ? Icons.check_circle_rounded
                            : (isUnderMinOrder ? Icons.lock_outline_rounded : Icons.local_shipping_outlined),
                        size: 16,
                        color: isGoalAchieved ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        milestoneTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textPri,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/coin.png', width: 14, height: 14),
                  const SizedBox(width: 4),
                  Text(
                    '$subtotalCoins / $targetCoins',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isGoalAchieved ? const Color(0xFF10B981) : const Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 2. Animated Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              width: double.infinity,
              child: Stack(
                children: [
                  // Background Track
                  Container(
                    color: isDark ? const Color(0xFF1E222D) : const Color(0xFFE2E8F0),
                  ),
                  // Animated Foreground Bar
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    tween: Tween<double>(begin: 0.0, end: progress),
                    builder: (context, val, _) {
                      return FractionallySizedBox(
                        widthFactor: val,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isGoalAchieved
                                  ? [
                                      const Color(0xFF34D399),
                                      const Color(0xFF10B981),
                                    ]
                                  : [
                                      const Color(0xFFFBBF24),
                                      const Color(0xFFF59E0B),
                                    ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 3. Motivational Prompt & Action Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  promptText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isGoalAchieved
                        ? const Color(0xFF10B981)
                        : (isUnderMinOrder ? const Color(0xFFD97706) : textSec),
                    height: 1.25,
                  ),
                ),
              ),
              if (!isGoalAchieved && onBrowseMore != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onBrowseMore!();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '+ Add Items',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD97706),
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 9,
                          color: Color(0xFFD97706),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),

          // 4. Wallet Warnings Banner
          if (isUnderMinBalance) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColor.error.withValues(alpha: 0.20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 15,
                    color: AppColor.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Min $minWalletCoinsRequired Coins required in wallet to purchase (Balance: $userCoins Coins)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColor.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (isWalletShortfall) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColor.error.withValues(alpha: 0.20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: AppColor.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Cart exceeds your wallet by $shortfall Coins (Balance: $userCoins Coins)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColor.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
