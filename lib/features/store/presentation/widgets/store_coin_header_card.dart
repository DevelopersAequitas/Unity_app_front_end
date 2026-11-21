import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_wallet_entity.dart';

/// Ultra-premium luxury metallic card displaying user coin wallet balance,
/// status tier, and coin rewards.
class StoreCoinHeaderCard extends StatelessWidget {
  final StoreWalletEntity? wallet;
  final int defaultCoinBalance;
  final VoidCallback? onTap;

  const StoreCoinHeaderCard({
    super.key,
    this.wallet,
    this.defaultCoinBalance = 0,
    this.onTap,
  });

  static String formatCoins(num value) {
    final parts = value.toString().split('.');
    parts[0] = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return parts.join('.');
  }

  @override
  Widget build(BuildContext context) {
    final balance = wallet?.balance ?? defaultCoinBalance;
    final formattedBalance = formatCoins(balance);
    final isFrozen = wallet?.isFrozen ?? false;
    final bonus = wallet?.bonusBalance ?? 0;
    final lifetime = wallet?.lifetimeEarned ?? 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          // Executive metallic obsidian gradient
          gradient: const LinearGradient(
            colors: [Color(0xFF0A0F1D), Color(0xFF131D36), Color(0xFF0F172A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.30),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Ambient subtle radial light glow top right
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFF59E0B).withValues(alpha: 0.22),
                      const Color(0xFFF59E0B).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Pill Row: Badge & Status
                  Row(
                    children: [
                      // Container(
                      //   padding: const EdgeInsets.symmetric(
                      //     horizontal: 10,
                      //     vertical: 4,
                      //   ),
                      //   decoration: BoxDecoration(
                      //     color: Colors.white.withValues(alpha: 0.08),
                      //     borderRadius: BorderRadius.circular(20),
                      //     border: Border.all(
                      //       color: const Color(
                      //         0xFFF59E0B,
                      //       ).withValues(alpha: 0.35),
                      //       width: 0.8,
                      //     ),
                      //   ),
                      //   child: Row(
                      //     mainAxisSize: MainAxisSize.min,
                      //     children: [
                      //       const Icon(
                      //         Icons.stars_rounded,
                      //         size: 13,
                      //         color: Color(0xFFFBBF24),
                      //       ),
                      //       const SizedBox(width: 5),
                      //       const Text(
                      //         'PEERS VIP REWARDS',
                      //         style: TextStyle(
                      //           color: Color(0xFFFDE68A),
                      //           fontSize: 9.5,
                      //           fontWeight: FontWeight.w700,
                      //           letterSpacing: 0.8,
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      const Spacer(),
                      // if (isFrozen)
                      //   Container(
                      //     padding: const EdgeInsets.symmetric(
                      //       horizontal: 8,
                      //       vertical: 3,
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: AppColor.error.withValues(alpha: 0.85),
                      //       borderRadius: BorderRadius.circular(10),
                      //     ),
                      //     child: const Text(
                      //       'Locked',
                      //       style: TextStyle(
                      //         color: Colors.white,
                      //         fontSize: 10,
                      //         fontWeight: FontWeight.w600,
                      //       ),
                      //     ),
                      //   )
                      // else
                      //   Container(
                      //     padding: const EdgeInsets.symmetric(
                      //       horizontal: 8,
                      //       vertical: 3,
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white.withValues(alpha: 0.06),
                      //       borderRadius: BorderRadius.circular(10),
                      //       border: Border.all(
                      //         color: const Color(
                      //           0xFF10B981,
                      //         ).withValues(alpha: 0.3),
                      //       ),
                      //     ),
                      // child: Row(
                      //   mainAxisSize: MainAxisSize.min,
                      //   children: [
                      //     Container(
                      //       width: 6,
                      //       height: 6,
                      //       decoration: const BoxDecoration(
                      //         color: Color(0xFF10B981),
                      //         shape: BoxShape.circle,
                      //       ),
                      //     ),
                      //     const SizedBox(width: 5),
                      //     const Text(
                      //       'Active Wallet',
                      //       style: TextStyle(
                      //         color: Color(0xFFE2E8F0),
                      //         fontSize: 10,
                      //         fontWeight: FontWeight.w500,
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Middle Row: Balance & 3D Gold Emblem
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AVAILABLE COIN BALANCE',
                              style: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    formattedBalance,
                                    style: AppTypography.displayLarge.copyWith(
                                      color: const Color(0xFFFBBF24),
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.5,
                                      shadows: [
                                        Shadow(
                                          color: const Color(
                                            0xFFF59E0B,
                                          ).withValues(alpha: 0.5),
                                          blurRadius: 14,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Coins',
                                    style: TextStyle(
                                      color: Color(0xFFFDE68A),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 3D Circular Coin Emblem with Double-Ring Glow
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(
                            0xFFF59E0B,
                          ).withValues(alpha: 0.12),
                          border: Border.all(
                            color: const Color(
                              0xFFF59E0B,
                            ).withValues(alpha: 0.40),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFF59E0B,
                              ).withValues(alpha: 0.28),
                              blurRadius: 18,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.25),
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/coin.png',
                                width: 38,
                                height: 38,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Bottom Divider & Perks Ticker
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 13,
                        color: const Color(0xFFFBBF24).withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          bonus > 0
                              ? 'Includes ${formatCoins(bonus)} bonus coins • Instant checkout'
                              : lifetime > 0
                              ? '${formatCoins(lifetime)} lifetime earned • Redeem on 100+ items'
                              : 'Redeem directly for products',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
