import 'package:flutter/material.dart';
import 'address_autocomplete_field.dart';
import 'indian_locations_data.dart';

class AddressFormFields extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController line1Ctrl;
  final TextEditingController cityCtrl;
  final TextEditingController stateCtrl;
  final TextEditingController pincodeCtrl;

  const AddressFormFields({
    super.key,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.line1Ctrl,
    required this.cityCtrl,
    required this.stateCtrl,
    required this.pincodeCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _field(nameCtrl, 'Full Name', Icons.person_outline),
        const SizedBox(height: 10),
        _field(phoneCtrl, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
        const SizedBox(height: 10),
        _field(line1Ctrl, 'Flat / House / Street Address', Icons.home_outlined, maxLines: 2),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: AddressAutocompleteField(
                controller: cityCtrl,
                label: 'City',
                icon: Icons.location_city_outlined,
                suggestions: indianCitiesList,
                onSelected: (city) {
                  if (stateCtrl.text.trim().isEmpty && cityToStateMap.containsKey(city)) {
                    stateCtrl.text = cityToStateMap[city]!;
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AddressAutocompleteField(
                controller: stateCtrl,
                label: 'State',
                icon: Icons.map_outlined,
                suggestions: indianStatesList,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _field(pincodeCtrl, 'Pincode (6 digits)', Icons.pin_drop_outlined, keyboardType: TextInputType.number),
      ],
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {TextInputType? keyboardType, int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14),
      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
      ),
    );
  }
}
