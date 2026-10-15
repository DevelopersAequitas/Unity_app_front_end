import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class CancelOrderDialog extends StatefulWidget {
  final ValueChanged<String> onConfirm;

  const CancelOrderDialog({super.key, required this.onConfirm});

  static Future<void> show(BuildContext context, {required ValueChanged<String> onConfirm}) =>
      showDialog(context: context, builder: (_) => CancelOrderDialog(onConfirm: onConfirm));

  @override
  State<CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<CancelOrderDialog> {
  final _reasonCtrl = TextEditingController();
  String _selectedReason = 'Ordered by mistake';
  final _quickReasons = const ['Ordered by mistake', 'Changed my mind', 'Delivery too long', 'Other reason'];

  @override
  void dispose() { _reasonCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: AppColor.error.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: const Icon(Icons.remove_shopping_cart_outlined, size: 20, color: AppColor.error),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Cancel Order', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textPri)),
                  Text('Coins refunded immediately', style: TextStyle(fontSize: 12, color: textSec)),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg,
                borderRadius: BorderRadius.circular(10), border: Border.all(color: borderColor),
              ),
              child: Row(children: [
                Image.asset('assets/images/coin.png', width: 18, height: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('All spent Unity Coins will be refunded instantly back into your wallet balance.', style: TextStyle(fontSize: 11.5, color: textSec, height: 1.3))),
              ]),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _quickReasons.map((r) {
                final selected = _selectedReason == r;
                return ChoiceChip(
                  label: Text(r, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: selected ? AppColor.error : textSec)),
                  selected: selected,
                  selectedColor: AppColor.error.withValues(alpha: 0.12),
                  checkmarkColor: AppColor.error,
                  backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg,
                  side: BorderSide(color: selected ? AppColor.error.withValues(alpha: 0.4) : borderColor),
                  onSelected: (val) {
                    if (val) setState(() => _selectedReason = r);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(side: BorderSide(color: borderColor), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: Text('Keep Order', style: TextStyle(color: textPri, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      final r = _reasonCtrl.text.trim();
                      widget.onConfirm(r.isEmpty ? _selectedReason : '$_selectedReason: $r');
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColor.error, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: const Text('Cancel & Refund', style: TextStyle(fontWeight: FontWeight.w500)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
