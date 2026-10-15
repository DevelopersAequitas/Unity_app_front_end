import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_delivery_partner_entity.dart';

class OrderDetailDeliveryPartnerCard extends StatelessWidget {
  final StoreDeliveryPartnerEntity? deliveryPartner;
  final bool isPhysical;

  const OrderDetailDeliveryPartnerCard({
    super.key,
    required this.deliveryPartner,
    this.isPhysical = true,
  });

  Future<void> _makeCall(BuildContext context, String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (clean.isEmpty) return;
    final uri = Uri.parse('tel:$clean');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open phone dialer')));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (!isPhysical || deliveryPartner == null) return const SizedBox.shrink();
    final p = deliveryPartner!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColor.primaryPink.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.local_shipping_outlined, size: 20, color: AppColor.primaryPink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery Partner', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
                    Text(p.courierName ?? 'Express Courier', style: AppTypography.bodySmall.copyWith(color: textSecondary)),
                  ],
                ),
              ),
              if (p.status != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColor.accentGreen.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                  child: Text(p.status!, style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w500, color: AppColor.accentGreen)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 0.8),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColor.primaryBlue.withValues(alpha: 0.12),
                child: const Icon(Icons.person_outline_rounded, color: AppColor.primaryBlue, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
                    if (p.trackingNumber != null || p.vehicleNumber != null)
                      Text([if (p.trackingNumber != null) 'Contact: ${p.trackingNumber}', if (p.vehicleNumber != null) p.vehicleNumber].join(' • '), style: AppTypography.bodySmall.copyWith(color: textSecondary)),
                  ],
                ),
              ),
              if (p.phone.isNotEmpty)
                InkWell(
                  onTap: () => _makeCall(context, p.phone),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(12)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.call_rounded, size: 16, color: Colors.white),
                      SizedBox(width: 6),
                      Text('Call', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.white, fontSize: 13)),
                    ]),
                  ),
                ),
            ],
          ),
          if (p.estimatedDelivery != null) ...[
            const SizedBox(height: 10),
            Row(children: [Icon(Icons.access_time_rounded, size: 14, color: textSecondary), const SizedBox(width: 6), Text('Expected: ${p.estimatedDelivery}', style: AppTypography.bodySmall.copyWith(color: textSecondary))]),
          ],
        ],
      ),
    );
  }
}
