import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import 'store_policies_menu_sheet.dart';

class StorePoliciesSection extends StatelessWidget {
  const StorePoliciesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final cardBorder = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: () => StorePoliciesMenuSheet.show(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _trustItem(Icons.verified_outlined, '100% Genuine', textPri, textSec),
                  _divider(isDark),
                  _trustItem(Icons.assignment_return_outlined, 'Easy Returns', textPri, textSec),
                  _divider(isDark),
                  _trustItem(Icons.local_shipping_outlined, 'Fast Delivery', textPri, textSec),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: isDark ? AppColor.darkBorder : AppColor.lightBorder),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColor.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.shield_outlined, size: 16, color: AppColor.primaryBlue),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Store Policies & Guidelines',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPri),
                        ),
                        Text(
                          'Returns, Shipping, Cancellation & Coin Rules',
                          style: TextStyle(fontSize: 11, color: textSec, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColor.primaryBlue)),
                      const SizedBox(width: 3),
                      Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColor.primaryBlue),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trustItem(IconData icon, String label, Color textPri, Color textSec) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColor.primaryBlue),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: textPri)),
      ],
    );
  }

  Widget _divider(bool isDark) {
    return Container(
      width: 1, height: 12,
      color: isDark ? Colors.white12 : Colors.black12,
    );
  }
}
