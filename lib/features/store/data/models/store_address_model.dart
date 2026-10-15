import '../../domain/entities/store_address_entity.dart';

class StoreAddressModel {
  final String id;
  final String fullName;
  final String phone;
  final String addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String city;
  final String state;
  final String pincode;
  final String addressType;
  final bool isDefault;

  const StoreAddressModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.addressLine1,
    this.addressLine2,
    this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    this.addressType = 'HOME',
    this.isDefault = false,
  });

  factory StoreAddressModel.fromJson(Map<String, dynamic> json) {
    return StoreAddressModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? json['phone_number']?.toString() ?? '',
      addressLine1: json['line_1']?.toString() ??
          json['line1']?.toString() ??
          json['address_line1']?.toString() ??
          json['address_line_1']?.toString() ??
          json['address']?.toString() ?? '',
      addressLine2: json['line_2']?.toString() ??
          json['line2']?.toString() ??
          json['address_line2']?.toString() ??
          json['address_line_2']?.toString(),
      landmark: json['landmark']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? json['postal_code']?.toString() ?? json['zip']?.toString() ?? '',
      addressType: json['address_type']?.toString() ?? json['type']?.toString() ?? 'HOME',
      isDefault: json['is_default'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    final type = addressType.isNotEmpty ? addressType : 'HOME';
    return {
      'line_1': addressLine1,
      'line1': addressLine1,
      'address_line1': addressLine1,
      'address_line_1': addressLine1,
      'address': addressLine1,
      'street': addressLine1,
      'line_2': addressLine2 ?? '',
      'line2': addressLine2 ?? '',
      'address_line2': addressLine2 ?? '',
      'address_line_2': addressLine2 ?? '',
      'full_name': fullName,
      'name': fullName,
      'phone': phone,
      'mobile': phone,
      'phone_number': phone,
      'landmark': landmark ?? '',
      'city': city,
      'state': state,
      'pincode': pincode,
      'postal_code': pincode,
      'zip': pincode,
      'zip_code': pincode,
      'address_type': type,
      'type': type,
      'country': 'India',
      'is_default': isDefault,
    };
  }

  StoreAddressEntity toEntity() {
    return StoreAddressEntity(
      id: id,
      fullName: fullName,
      phone: phone,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      landmark: landmark,
      city: city,
      state: state,
      pincode: pincode,
      addressType: addressType,
      isDefault: isDefault,
    );
  }
}
