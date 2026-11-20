import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_order_entity.dart';
import '../widgets/store_coin_celebration.dart';

class OrderSuccessScreen extends StatelessWidget {
  final StoreOrderEntity order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final surfaceColor = isDark ? Colors.white.withValues(alpha: 0.05) : AppColor.lightSurface;
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.12) : AppColor.lightBorder;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).popUntil((r) => r.settings.name == AppRoutes.storeHome || r.isFirst);
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg,
        appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: Colors.transparent, elevation: 0),
        body: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF10B981).withValues(alpha: 0.14),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 44),
                ),
                const SizedBox(height: 24),
                Text('Order Confirmed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: textPri)),
                const SizedBox(height: 8),
                Text('Order #${order.orderNumber}', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w400, color: textSec)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Coins Debited', style: TextStyle(fontSize: 13, color: textSec)),
                          Row(
                            children: [
                              Image.asset('assets/images/coin.png', width: 16, height: 16),
                              const SizedBox(width: 5),
                              Text('${order.totalCoinsPaid} Coins', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFD97706))),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Items Ordered', style: TextStyle(fontSize: 13, color: textSec)),
                          Text('${order.items.length} items', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPri)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: AppColor.brandGradient,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(AppRoutes.orderDetail, arguments: order);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text('View Order Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.settings.name == AppRoutes.storeHome || route.isFirst);
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: Text(
                      'Back to Peers Store',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textPri,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
            const StoreConfettiCelebrationView(),
          ],
        ),
      ),
    );
  }
}
