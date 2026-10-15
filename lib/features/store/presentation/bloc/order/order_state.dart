import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_order_entity.dart';
import '../../../domain/entities/store_tracking_entity.dart';

enum OrderStatusState { initial, loading, success, failure }

class OrderState extends Equatable {
  final OrderStatusState status;
  final List<StoreOrderEntity> orders;
  final StoreOrderEntity? selectedOrder;
  final StoreTrackingEntity? tracking;
  final bool isCancelling;
  final String? cancelSuccessMessage;
  final bool isSubmittingReturn;
  final String? returnSuccessMessage;
  final Map<String, String> orderReturnStatuses;
  final String? errorMessage;

  const OrderState({
    this.status = OrderStatusState.initial,
    this.orders = const [],
    this.selectedOrder,
    this.tracking,
    this.isCancelling = false,
    this.cancelSuccessMessage,
    this.isSubmittingReturn = false,
    this.returnSuccessMessage,
    this.orderReturnStatuses = const {},
    this.errorMessage,
  });

  OrderState copyWith({
    OrderStatusState? status,
    List<StoreOrderEntity>? orders,
    StoreOrderEntity? selectedOrder,
    bool clearSelectedOrder = false,
    StoreTrackingEntity? tracking,
    bool? isCancelling,
    String? cancelSuccessMessage,
    bool? isSubmittingReturn,
    String? returnSuccessMessage,
    Map<String, String>? orderReturnStatuses,
    String? errorMessage,
  }) {
    return OrderState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      selectedOrder: clearSelectedOrder ? null : (selectedOrder ?? this.selectedOrder),
      tracking: tracking ?? this.tracking,
      isCancelling: isCancelling ?? this.isCancelling,
      cancelSuccessMessage: cancelSuccessMessage,
      isSubmittingReturn: isSubmittingReturn ?? this.isSubmittingReturn,
      returnSuccessMessage: returnSuccessMessage,
      orderReturnStatuses: orderReturnStatuses ?? this.orderReturnStatuses,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        orders,
        selectedOrder,
        tracking,
        isCancelling,
        cancelSuccessMessage,
        isSubmittingReturn,
        returnSuccessMessage,
        orderReturnStatuses,
        errorMessage,
      ];
}
