import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_order_entity.dart';

class OrderPackingSlipButton extends StatefulWidget {
  final StoreOrderEntity order;

  const OrderPackingSlipButton({super.key, required this.order});

  @override
  State<OrderPackingSlipButton> createState() => _OrderPackingSlipButtonState();
}

class _OrderPackingSlipButtonState extends State<OrderPackingSlipButton> {
  bool _isLoading = false;

  Future<void> _downloadSlip() async {
    setState(() => _isLoading = true);
    final base = AppEnvironment.baseUrl.split('/api')[0];
    final url = widget.order.slipUrl ?? '$base/api/v1/orders/${widget.order.id}/slip';
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open packing slip URL')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to open packing slip')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isLoading ? null : _downloadSlip,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.picture_as_pdf_outlined, size: 20, color: AppColor.primaryBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Download Packing Slip', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: textPri)),
                    const SizedBox(height: 2),
                    Text('Official itemized receipt & invoice PDF', style: TextStyle(fontSize: 11.5, color: textSec, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (_isLoading)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.primaryBlue))
              else
                const Icon(Icons.download_rounded, size: 20, color: AppColor.primaryBlue),
            ],
          ),
        ),
      ),
    );
  }
}
