import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/location_picker_sheet.dart';
import '../../domain/entities/store_address_entity.dart';
import '../utils/address_user_autofill.dart';
import 'address_form_fields.dart';
import 'map_location_banner.dart';

class AddAddressSheet extends StatefulWidget {
  final ValueChanged<StoreAddressEntity> onSaved;
  final LocationPickerResult? initialLocation;

  const AddAddressSheet({super.key, required this.onSaved, this.initialLocation});

  @override
  State<AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _line1Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) _applyLocation(widget.initialLocation!);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AddressUserAutofill.fill(context, nameCtrl: _nameCtrl, phoneCtrl: _phoneCtrl, cityCtrl: _cityCtrl, stateCtrl: _stateCtrl, pincodeCtrl: _pincodeCtrl, line1Ctrl: _line1Ctrl);
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _line1Ctrl.dispose();
    _cityCtrl.dispose(); _stateCtrl.dispose(); _pincodeCtrl.dispose();
    super.dispose();
  }

  void _applyLocation(LocationPickerResult loc) {
    _line1Ctrl.text = loc.address;
    final pin = loc.pincode ?? RegExp(r'\b([1-9][0-9]{5})\b').firstMatch(loc.address)?.group(1);
    if (pin != null) _pincodeCtrl.text = pin;
    final parts = loc.address.split(',').map((s) => s.trim()).toList();
    if (parts.length >= 3) {
      final stateClean = parts[parts.length - 2].replaceAll(RegExp(r'\d+'), '').trim();
      if (stateClean.isNotEmpty) _stateCtrl.text = stateClean;
      _cityCtrl.text = parts[parts.length - 3];
    }
  }

  Future<void> _pickOnMap() async {
    final result = await LocationPickerSheet.show(context);
    if (!mounted || result == null) return;
    setState(() => _applyLocation(result));
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    widget.onSaved(StoreAddressEntity(
      id: '', fullName: _nameCtrl.text.trim(), phone: _phoneCtrl.text.trim(),
      addressLine1: _line1Ctrl.text.trim(), city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(), pincode: _pincodeCtrl.text.trim(),
      addressType: 'HOME', isDefault: true,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: math.max(
          MediaQuery.of(context).viewInsets.bottom,
          math.max(
            MediaQuery.viewPaddingOf(context).bottom,
            MediaQuery.paddingOf(context).bottom,
          ),
        ) + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Add Delivery Address', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500)),
                IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => Navigator.pop(context), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
              ]),
              const SizedBox(height: 12),
              MapLocationBanner(onTap: _pickOnMap),
              const SizedBox(height: 14),
              AddressFormFields(nameCtrl: _nameCtrl, phoneCtrl: _phoneCtrl, line1Ctrl: _line1Ctrl, cityCtrl: _cityCtrl, stateCtrl: _stateCtrl, pincodeCtrl: _pincodeCtrl),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Save & Deliver Here', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
