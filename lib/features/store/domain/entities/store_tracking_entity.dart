import 'package:equatable/equatable.dart';

class StoreTrackingStepEntity extends Equatable {
  final String status;
  final String title;
  final String? description;
  final DateTime? timestamp;
  final bool isCompleted;

  const StoreTrackingStepEntity({
    required this.status,
    required this.title,
    this.description,
    this.timestamp,
    required this.isCompleted,
  });

  @override
  List<Object?> get props => [
        status,
        title,
        description,
        timestamp,
        isCompleted,
      ];
}

class StoreTrackingEntity extends Equatable {
  final String orderId;
  final String orderNumber;
  final String currentStatus;
  final String? courierName;
  final String? trackingNumber;
  final String? trackingUrl;
  final DateTime? estimatedDelivery;
  final List<StoreTrackingStepEntity> steps;

  const StoreTrackingEntity({
    required this.orderId,
    required this.orderNumber,
    required this.currentStatus,
    this.courierName,
    this.trackingNumber,
    this.trackingUrl,
    this.estimatedDelivery,
    required this.steps,
  });

  @override
  List<Object?> get props => [
        orderId,
        orderNumber,
        currentStatus,
        courierName,
        trackingNumber,
        trackingUrl,
        estimatedDelivery,
        steps,
      ];
}
