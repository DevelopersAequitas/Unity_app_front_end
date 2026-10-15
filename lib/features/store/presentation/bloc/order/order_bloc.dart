import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/features/store/domain/entities/store_order_entity.dart';
import '../../../domain/usecases/cancel_order_usecase.dart';
import '../../../domain/usecases/submit_return_usecase.dart';
import '../../../domain/usecases/get_order_detail_usecase.dart';
import '../../../domain/usecases/get_order_tracking_usecase.dart';
import '../../../domain/usecases/get_orders_usecase.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetOrdersUseCase getOrdersUseCase;
  final GetOrderDetailUseCase getOrderDetailUseCase;
  final CancelOrderUseCase cancelOrderUseCase;
  final SubmitReturnUseCase submitReturnUseCase;
  final GetOrderTrackingUseCase getOrderTrackingUseCase;

  OrderBloc({
    required this.getOrdersUseCase,
    required this.getOrderDetailUseCase,
    required this.cancelOrderUseCase,
    required this.submitReturnUseCase,
    required this.getOrderTrackingUseCase,
  }) : super(const OrderState()) {
    on<OrderListRequested>(_onListRequested);
    on<OrderDetailRequested>(_onDetailRequested);
    on<OrderCancelRequested>(_onCancelRequested);
    on<OrderReturnRequested>(_onReturnRequested);
    on<OrderTrackingRequested>(_onTrackingRequested);
    on<OrderMessageCleared>((event, emit) => emit(state.copyWith()));
  }

  Future<void> _onListRequested(
    OrderListRequested event,
    Emitter<OrderState> emit,
  ) async {
    if (!event.refresh && state.orders.isEmpty) {
      emit(state.copyWith(status: OrderStatusState.loading));
    }
    try {
      final orders = await getOrdersUseCase(status: event.status);
      final mappedOrders = orders.map((o) {
        final effectiveRet = o.returnStatus ?? state.orderReturnStatuses[o.id];
        if (effectiveRet != null) {
          return o.copyWith(
            canReturn: false,
            returnStatus: effectiveRet,
          );
        }
        return o;
      }).toList();
      emit(state.copyWith(
        status: OrderStatusState.success,
        orders: mappedOrders,
      ));
    } catch (e) {
      if (state.orders.isEmpty) {
        emit(state.copyWith(
          status: OrderStatusState.failure,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ));
      }
    }
  }

  Future<void> _onDetailRequested(
    OrderDetailRequested event,
    Emitter<OrderState> emit,
  ) async {
    final isAlreadyLoaded = state.selectedOrder?.id == event.orderId;
    final existing = isAlreadyLoaded ? state.selectedOrder : state.orders.where((o) => o.id == event.orderId).firstOrNull;

    if (!isAlreadyLoaded) {
      if (existing != null) {
        emit(state.copyWith(selectedOrder: existing));
      } else {
        emit(state.copyWith(status: OrderStatusState.loading, clearSelectedOrder: true));
      }
    }

    try {
      final order = await getOrderDetailUseCase(event.orderId);
      final effectiveReturnStatus = order.returnStatus ?? state.orderReturnStatuses[event.orderId];
      final bool hasReturn = effectiveReturnStatus != null;

      final base = state.selectedOrder?.id == event.orderId ? state.selectedOrder : existing;
      final mergedOrder = (base != null)
          ? StoreOrderEntity(
              id: order.id.isNotEmpty ? order.id : base.id,
              orderNumber: order.orderNumber.isNotEmpty ? order.orderNumber : base.orderNumber,
              status: order.status.isNotEmpty ? order.status : base.status,
              paymentStatus: order.paymentStatus.isNotEmpty ? order.paymentStatus : base.paymentStatus,
              deliveryType: order.deliveryType.isNotEmpty ? order.deliveryType : base.deliveryType,
              subtotalCoins: order.subtotalCoins > 0 ? order.subtotalCoins : base.subtotalCoins,
              deliveryChargeCoins: order.deliveryChargeCoins > 0 ? order.deliveryChargeCoins : base.deliveryChargeCoins,
              discountCoins: order.discountCoins > 0 ? order.discountCoins : base.discountCoins,
              totalCoinsPaid: order.totalCoinsPaid > 0 ? order.totalCoinsPaid : base.totalCoinsPaid,
              earnedCoinsDebited: order.earnedCoinsDebited > 0 ? order.earnedCoinsDebited : base.earnedCoinsDebited,
              bonusCoinsDebited: order.bonusCoinsDebited > 0 ? order.bonusCoinsDebited : base.bonusCoinsDebited,
              createdAt: order.createdAt ?? base.createdAt,
              shippingAddress: order.shippingAddress ?? base.shippingAddress,
              deliveryPartner: order.deliveryPartner ?? base.deliveryPartner,
              items: order.items.isNotEmpty ? order.items : base.items,
              canCancel: order.canCancel,
              canTrack: order.canTrack || base.canTrack,
              canReturn: hasReturn ? false : order.canReturn,
              returnStatus: effectiveReturnStatus,
              returnNumber: order.returnNumber ?? base.returnNumber,
              slipUrl: order.slipUrl ?? base.slipUrl,
              canDownloadSlip: order.canDownloadSlip || base.canDownloadSlip,
            )
          : (hasReturn ? order.copyWith(canReturn: false, returnStatus: effectiveReturnStatus) : order);

      final updatedStatuses = Map<String, String>.from(state.orderReturnStatuses);
      if (effectiveReturnStatus != null) {
        updatedStatuses[event.orderId] = effectiveReturnStatus;
      }

      final updatedOrders = state.orders.map((o) => o.id == mergedOrder.id ? mergedOrder : o).toList();
      emit(state.copyWith(
        status: OrderStatusState.success,
        selectedOrder: mergedOrder,
        orders: updatedOrders,
        orderReturnStatuses: updatedStatuses,
      ));
    } catch (e) {
      if (!isAlreadyLoaded && existing == null) {
        emit(state.copyWith(
          status: OrderStatusState.failure,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ));
      }
    }
  }

  Future<void> _onCancelRequested(
    OrderCancelRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(isCancelling: true));
    try {
      await cancelOrderUseCase(event.orderId, event.reason);
      emit(state.copyWith(
        isCancelling: false,
        cancelSuccessMessage: 'Order cancelled and coins refunded successfully',
      ));
      add(OrderDetailRequested(event.orderId));
      add(const OrderListRequested(refresh: true));
    } catch (e) {
      emit(state.copyWith(
        isCancelling: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onTrackingRequested(
    OrderTrackingRequested event,
    Emitter<OrderState> emit,
  ) async {
    try {
      final tracking = await getOrderTrackingUseCase(event.orderId);
      emit(state.copyWith(tracking: tracking));
    } catch (_) {}
  }

  Future<void> _onReturnRequested(
    OrderReturnRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(isSubmittingReturn: true));
    try {
      await submitReturnUseCase(
        event.orderId,
        event.reason,
        description: event.description,
        photos: event.photos,
        orderItemId: event.orderItemId,
      );
      final updatedStatuses = Map<String, String>.from(state.orderReturnStatuses);
      updatedStatuses[event.orderId] = 'REQUESTED';

      StoreOrderEntity? updated = state.selectedOrder;
      if (updated != null && updated.id == event.orderId) {
        updated = updated.copyWith(
          status: 'RETURN_REQUESTED',
          returnStatus: 'REQUESTED',
          canReturn: false,
        );
      }
      emit(state.copyWith(
        isSubmittingReturn: false,
        selectedOrder: updated,
        orderReturnStatuses: updatedStatuses,
        returnSuccessMessage: 'Return request submitted successfully. Awaiting admin review.',
      ));
      add(OrderDetailRequested(event.orderId));
      add(const OrderListRequested(refresh: true));
    } catch (e) {
      final raw = e.toString().replaceFirst('Exception: ', '').trim();
      emit(state.copyWith(
        isSubmittingReturn: false,
        errorMessage: raw.isNotEmpty ? raw : 'Failed to submit return request',
      ));
    }
  }
}
