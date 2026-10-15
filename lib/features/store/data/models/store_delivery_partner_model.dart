import '../../domain/entities/store_delivery_partner_entity.dart';

class StoreDeliveryPartnerModel {
  final String name;
  final String phone;
  final String? courierName;
  final String? trackingNumber;
  final String? vehicleNumber;
  final String? status;
  final String? estimatedDelivery;

  const StoreDeliveryPartnerModel({
    required this.name,
    required this.phone,
    this.courierName,
    this.trackingNumber,
    this.vehicleNumber,
    this.status,
    this.estimatedDelivery,
  });

  factory StoreDeliveryPartnerModel.fromJson(Map<String, dynamic> json) {
    return StoreDeliveryPartnerModel(
      name: json['delivery_person_name']?.toString() ??
          json['name']?.toString() ??
          json['agent_name']?.toString() ??
          json['delivery_boy_name']?.toString() ??
          json['partner_name']?.toString() ??
          'Delivery Executive',
      phone: json['delivery_person_phone']?.toString() ??
          json['phone']?.toString() ??
          json['contact']?.toString() ??
          json['mobile']?.toString() ??
          json['phone_number']?.toString() ??
          json['contact_number']?.toString() ??
          '',
      courierName: json['courier_name']?.toString() ??
          json['courier']?.toString() ??
          json['company']?.toString() ??
          json['service_name']?.toString() ??
          'Express Delivery',
      trackingNumber: json['tracking_number']?.toString() ??
          json['awb_number']?.toString() ??
          json['awb']?.toString() ??
          json['tracking_id']?.toString(),
      vehicleNumber: json['vehicle_number']?.toString() ??
          json['vehicle_no']?.toString(),
      status: json['status']?.toString() ?? 'Out for Delivery',
      estimatedDelivery: json['estimated_delivery']?.toString() ??
          json['eta']?.toString() ??
          json['expected_delivery']?.toString(),
    );
  }

  StoreDeliveryPartnerEntity toEntity() {
    return StoreDeliveryPartnerEntity(
      name: name,
      phone: phone,
      courierName: courierName,
      trackingNumber: trackingNumber,
      vehicleNumber: vehicleNumber,
      status: status,
      estimatedDelivery: estimatedDelivery,
    );
  }
}
