import 'package:equatable/equatable.dart';

class StorePickupPointEntity extends Equatable {
  final String id;
  final String hubName;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String operatingHours;
  final String contactPhone;

  const StorePickupPointEntity({
    required this.id,
    required this.hubName,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.operatingHours,
    required this.contactPhone,
  });

  @override
  List<Object?> get props => [
        id,
        hubName,
        address,
        city,
        state,
        pincode,
        operatingHours,
        contactPhone,
      ];

  String get name => hubName;
}
