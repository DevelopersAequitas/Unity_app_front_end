import '../../domain/entities/store_tracking_entity.dart';

class StoreTrackingStepModel {
  final String status;
  final String title;
  final String? description;
  final DateTime? timestamp;
  final bool isCompleted;

  const StoreTrackingStepModel({
    required this.status,
    required this.title,
    this.description,
    this.timestamp,
    required this.isCompleted,
  });

  factory StoreTrackingStepModel.fromJson(Map<String, dynamic> json) {
    return StoreTrackingStepModel(
      status: json['status']?.toString() ?? '',
      title: json['title']?.toString() ?? json['event']?.toString() ?? '',
      description: json['description']?.toString(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
      isCompleted: json['is_completed'] == true,
    );
  }

  StoreTrackingStepEntity toEntity() {
    return StoreTrackingStepEntity(
      status: status,
      title: title,
      description: description,
      timestamp: timestamp,
      isCompleted: isCompleted,
    );
  }
}

class StoreTrackingModel {
  final String orderId;
  final String orderNumber;
  final String currentStatus;
  final String? courierName;
  final String? trackingNumber;
  final String? trackingUrl;
  final DateTime? estimatedDelivery;
  final List<StoreTrackingStepModel> steps;

  const StoreTrackingModel({
    required this.orderId,
    required this.orderNumber,
    required this.currentStatus,
    this.courierName,
    this.trackingNumber,
    this.trackingUrl,
    this.estimatedDelivery,
    required this.steps,
  });

  factory StoreTrackingModel.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'] as List? ??
        json['timeline'] as List? ??
        json['history'] as List? ??
        [];
    return StoreTrackingModel(
      orderId: json['order_id']?.toString() ?? json['id']?.toString() ?? '',
      orderNumber: json['order_number']?.toString() ?? json['order_no']?.toString() ?? '',
      currentStatus: json['current_status']?.toString() ?? json['status']?.toString() ?? '',
      courierName: json['courier_name']?.toString() ?? json['carrier']?.toString(),
      trackingNumber: json['tracking_number']?.toString() ?? json['waybill']?.toString(),
      trackingUrl: json['tracking_url']?.toString(),
      estimatedDelivery: json['estimated_delivery'] != null
          ? DateTime.tryParse(json['estimated_delivery'].toString())
          : null,
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map((m) => StoreTrackingStepModel.fromJson(m))
          .toList(),
    );
  }

  StoreTrackingEntity toEntity() {
    return StoreTrackingEntity(
      orderId: orderId,
      orderNumber: orderNumber,
      currentStatus: currentStatus,
      courierName: courierName,
      trackingNumber: trackingNumber,
      trackingUrl: trackingUrl,
      estimatedDelivery: estimatedDelivery,
      steps: steps.map((s) => s.toEntity()).toList(),
    );
  }
}
