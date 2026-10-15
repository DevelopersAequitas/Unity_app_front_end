import 'package:equatable/equatable.dart';

class StoreAddressEntity extends Equatable {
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

  const StoreAddressEntity({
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

  String get formattedAddress {
    final line2 = addressLine2 != null && addressLine2!.isNotEmpty
        ? ', $addressLine2'
        : '';
    return '$addressLine1$line2, $city, $state - $pincode';
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        phone,
        addressLine1,
        addressLine2,
        landmark,
        city,
        state,
        pincode,
        addressType,
        isDefault,
      ];
}
