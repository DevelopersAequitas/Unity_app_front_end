import 'package:equatable/equatable.dart';

class StoreDeliveryPartnerEntity extends Equatable {
  final String name;
  final String phone;
  final String? courierName;
  final String? trackingNumber;
  final String? vehicleNumber;
  final String? status;
  final String? estimatedDelivery;

  const StoreDeliveryPartnerEntity({
    required this.name,
    required this.phone,
    this.courierName,
    this.trackingNumber,
    this.vehicleNumber,
    this.status,
    this.estimatedDelivery,
  });

  @override
  List<Object?> get props => [
        name,
        phone,
        courierName,
        trackingNumber,
        vehicleNumber,
        status,
        estimatedDelivery,
      ];
}
