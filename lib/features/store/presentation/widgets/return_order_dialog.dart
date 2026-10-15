import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_order_entity.dart';
import 'return_item_selector_section.dart';
import 'return_photo_picker_section.dart';

class ReturnOrderDialog extends StatefulWidget {
  final List<StoreOrderItemEntity> items;
  final void Function(String reason, String? description, List<String>? photos, String? orderItemId) onConfirm;
  const ReturnOrderDialog({super.key, this.items = const [], required this.onConfirm});
  static Future<void> show(BuildContext context, {List<StoreOrderItemEntity> items = const [], required void Function(String r, String? d, List<String>? p, String? itemId) onConfirm}) =>
      showDialog(context: context, builder: (_) => ReturnOrderDialog(items: items, onConfirm: onConfirm));
  @override
  State<ReturnOrderDialog> createState() => _ReturnOrderDialogState();
}

class _ReturnOrderDialogState extends State<ReturnOrderDialog> {
  final _descCtrl = TextEditingController();
  static const _reasons = [
    MapEntry('DEFECTIVE', 'Defective product'), MapEntry('DAMAGED', 'Damaged item'), MapEntry('WRONG_ITEM', 'Wrong item'),
    MapEntry('SIZE_MISFIT', 'Size issue'), MapEntry('QUALITY_ISSUE', 'Quality issue'), MapEntry('OTHER', 'Other reason'),
  ];
  String _selectedCode = 'DEFECTIVE';
  String? _selectedItemId;
  List<String> _photos = [];

  @override
  void initState() {
    super.initState();
    final returnable = widget.items.where((i) => i.isReturnable && (i.returnStatus == null || i.returnStatus!.isEmpty)).toList();
    _selectedItemId = returnable.isNotEmpty ? returnable.first.id : (widget.items.isNotEmpty ? widget.items.first.id : null);
  }

  @override
  void dispose() { _descCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColor.primaryPink.withValues(alpha: 0.10), shape: BoxShape.circle), child: const Icon(Icons.assignment_return_outlined, size: 20, color: AppColor.primaryPink)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Request Return', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textPri)),
                  Text('Admin review required within 7 days', style: TextStyle(fontSize: 11.5, color: textSec)),
                ])),
              ]),
              const SizedBox(height: 12),
              if (widget.items.length > 1) ...[
                ReturnItemSelectorSection(items: widget.items, selectedItemId: _selectedItemId, onItemSelected: (id) => setState(() => _selectedItemId = id)),
                const SizedBox(height: 12),
              ],
              Text('Select Reason', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: textPri)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6, runSpacing: 6,
                children: _reasons.map((e) => ChoiceChip(
                  showCheckmark: false,
                  label: Text(e.value, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: _selectedCode == e.key ? AppColor.primaryPink : textSec)),
                  selected: _selectedCode == e.key,
                  selectedColor: AppColor.primaryPink.withValues(alpha: 0.10),
                  backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg,
                  side: BorderSide(color: _selectedCode == e.key ? AppColor.primaryPink : border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  onSelected: (val) { if (val) setState(() => _selectedCode = e.key); },
                )).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl, maxLines: 2,
                style: TextStyle(fontSize: 12.5, color: textPri),
                decoration: InputDecoration(
                  hintText: 'Additional details or defect note (optional)',
                  hintStyle: TextStyle(fontSize: 12, color: textSec),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColor.primaryPink)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
              const SizedBox(height: 12),
              ReturnPhotoPickerSection(onPhotosChanged: (p) => setState(() => _photos = p)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: SizedBox(height: 44, child: OutlinedButton(onPressed: () => Navigator.pop(context), style: OutlinedButton.styleFrom(side: BorderSide(color: border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text('Cancel', style: TextStyle(color: textPri, fontWeight: FontWeight.w500))))),
                const SizedBox(width: 12),
                Expanded(child: Container(
                  height: 44,
                  decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 3))]),
                  child: ElevatedButton(
                    onPressed: () { final d = _descCtrl.text.trim(); Navigator.pop(context); widget.onConfirm(_selectedCode, d.isNotEmpty ? d : null, _photos.isNotEmpty ? _photos : null, _selectedItemId); },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: const Text('Submit Return', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                  ),
                )),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
