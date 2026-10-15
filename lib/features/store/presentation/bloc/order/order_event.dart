import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class OrderListRequested extends OrderEvent {
  final String? status;
  final bool refresh;

  const OrderListRequested({this.status, this.refresh = false});

  @override
  List<Object?> get props => [status, refresh];
}

class OrderDetailRequested extends OrderEvent {
  final String orderId;

  const OrderDetailRequested(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class OrderCancelRequested extends OrderEvent {
  final String orderId;
  final String reason;

  const OrderCancelRequested({required this.orderId, required this.reason});

  @override
  List<Object?> get props => [orderId, reason];
}

class OrderTrackingRequested extends OrderEvent {
  final String orderId;

  const OrderTrackingRequested(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class OrderReturnRequested extends OrderEvent {
  final String orderId;
  final String reason;
  final String? description;
  final List<String>? photos;
  final String? orderItemId;

  const OrderReturnRequested({
    required this.orderId,
    required this.reason,
    this.description,
    this.photos,
    this.orderItemId,
  });

  @override
  List<Object?> get props => [orderId, reason, description, photos, orderItemId];
}

class OrderMessageCleared extends OrderEvent {
  const OrderMessageCleared();
}
