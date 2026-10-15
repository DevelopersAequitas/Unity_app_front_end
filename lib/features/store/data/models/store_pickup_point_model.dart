import '../../domain/entities/store_pickup_point_entity.dart';

class StorePickupPointModel {
  final String id;
  final String hubName;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String operatingHours;
  final String contactPhone;

  const StorePickupPointModel({
    required this.id,
    required this.hubName,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.operatingHours,
    required this.contactPhone,
  });

  factory StorePickupPointModel.fromJson(Map<String, dynamic> json) {
    return StorePickupPointModel(
      id: json['id']?.toString() ?? '',
      hubName: json['hub_name']?.toString() ?? json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      operatingHours: json['operating_hours']?.toString() ?? '9:00 AM - 6:00 PM',
      contactPhone: json['contact_phone']?.toString() ?? json['phone']?.toString() ?? '',
    );
  }

  StorePickupPointEntity toEntity() {
    return StorePickupPointEntity(
      id: id,
      hubName: hubName,
      address: address,
      city: city,
      state: state,
      pincode: pincode,
      operatingHours: operatingHours,
      contactPhone: contactPhone,
    );
  }
}
