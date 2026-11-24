import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_membership_entity.dart';

class StoreMembershipSuccessDialog extends StatelessWidget {
  final StoreMembershipRenewResultEntity result;
  final VoidCallback onClose;

  const StoreMembershipSuccessDialog({super.key, required this.result, required this.onClose});

  static Future<void> show(
    BuildContext context, {
    required StoreMembershipRenewResultEntity result,
    required VoidCallback onClose,
  }) => showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StoreMembershipSuccessDialog(result: result, onClose: onClose),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 12,
        bottom: math.max(
          MediaQuery.of(context).viewInsets.bottom,
          math.max(
            MediaQuery.viewPaddingOf(context).bottom,
            MediaQuery.paddingOf(context).bottom,
          ),
        ) + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 18),
            Container(
              width: 68, height: 68,
              decoration: BoxDecoration(
                gradient: AppColor.brandGradient,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 4))],
              ),
              child: const Icon(Icons.verified_rounded, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 18),
            Text(
              'Membership Activated!',
              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPri, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Your Peer VIP Membership is active. You redeemed ${result.coinsPaid} Unity Coins.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(color: textSec, height: 1.4),
            ),
            if (result.endDate.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue.withValues(alpha: isDark ? 0.15 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColor.primaryBlue.withValues(alpha: 0.25)),
                ),
                child: Text(
                  'Valid until: ${result.endDate}',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColor.primaryBlue),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              width: double.infinity, height: 46,
              decoration: BoxDecoration(
                gradient: AppColor.brandGradient,
                borderRadius: BorderRadius.circular(23),
                boxShadow: [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: ElevatedButton(
                onPressed: () { Navigator.of(context).pop(); onClose(); },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
                ),
                child: const Text('Enjoy Membership Perks', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
