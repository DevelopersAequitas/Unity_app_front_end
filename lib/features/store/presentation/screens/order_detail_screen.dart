import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_order_entity.dart';
import '../bloc/order/order_bloc.dart';
import '../bloc/order/order_event.dart';
import '../bloc/order/order_state.dart';
import '../widgets/cancel_order_dialog.dart';
import '../widgets/order_cancel_button.dart';
import '../widgets/order_detail_address_card.dart';
import '../widgets/order_detail_delivery_partner_card.dart';
import '../widgets/order_detail_header_card.dart';
import '../widgets/order_detail_items_card.dart';
import '../widgets/order_detail_pricing_card.dart';
import '../widgets/order_packing_slip_button.dart';
import '../widgets/order_return_button.dart';
import '../widgets/order_tracking_sheet.dart';
import '../widgets/return_order_dialog.dart';
import '../widgets/return_requested_card.dart';
import '../widgets/store_order_timeline_stepper.dart';
import '../widgets/store_skeleton_loader.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final StoreOrderEntity? initialOrder;
  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen>
    with WidgetsBindingObserver {
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.orderId.isNotEmpty) {
      context.read<OrderBloc>().add(OrderDetailRequested(widget.orderId));
      _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (mounted)
          context.read<OrderBloc>().add(OrderDetailRequested(widget.orderId));
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        widget.orderId.isNotEmpty) {
      context.read<OrderBloc>().add(OrderDetailRequested(widget.orderId));
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _showTracking(BuildContext context, StoreOrderEntity order) {
    context.read<OrderBloc>().add(OrderTrackingRequested(widget.orderId));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocBuilder<OrderBloc, OrderState>(
        builder: (ctx, state) =>
            OrderTrackingSheet(tracking: state.tracking, order: order),
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    CancelOrderDialog.show(
      context,
      onConfirm: (r) => context.read<OrderBloc>().add(
        OrderCancelRequested(orderId: widget.orderId, reason: r),
      ),
    );
  }

  void _confirmReturn(BuildContext context) {
    final cur = context.read<OrderBloc>().state.selectedOrder;
    if (cur?.canReturn != true) return;
    ReturnOrderDialog.show(
      context,
      items: cur?.items ?? const [],
      onConfirm: (r, d, p, id) => context.read<OrderBloc>().add(
        OrderReturnRequested(
          orderId: widget.orderId,
          reason: r,
          description: d,
          photos: p,
          orderItemId: id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        final msg =
            state.cancelSuccessMessage ??
            state.returnSuccessMessage ??
            state.errorMessage;
        if (msg != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: state.errorMessage != null
                  ? AppColor.error
                  : AppColor.success,
            ),
          );
          context.read<OrderBloc>().add(const OrderMessageCleared());
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: Text(
            'Order Details',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          backgroundColor: cardBg,
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: textPrimary,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: borderColor),
          ),
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            final order =
                (state.selectedOrder?.id == widget.orderId
                    ? state.selectedOrder
                    : null) ??
                (widget.initialOrder?.id == widget.orderId
                    ? widget.initialOrder
                    : null) ??
                state.orders.where((o) => o.id == widget.orderId).firstOrNull;
            if (order == null && state.status == OrderStatusState.loading)
              return const Padding(
                padding: EdgeInsets.all(16),
                child: StoreSkeletonLoader(),
              );
            if (order == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColor.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Order details could not be found',
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<OrderBloc>().add(
                        OrderDetailRequested(widget.orderId),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final statusNorm = order.status.trim().toUpperCase().replaceAll(
              '-',
              '_',
            );
            final isNotEnded =
                statusNorm != 'CANCELLED' && statusNorm != 'FAILED';
            final activeReturn =
                order.returnStatus ??
                (statusNorm.contains('RETURN') ? statusNorm : null) ??
                state.orderReturnStatuses[order.id];
            final hasUnreturned = order.items.any(
              (it) =>
                  it.isReturnable &&
                  (it.returnStatus == null || it.returnStatus!.isEmpty),
            );
            final isReturnRequested =
                activeReturn != null ||
                order.items.any(
                  (it) =>
                      it.returnStatus != null && it.returnStatus!.isNotEmpty,
                );
            final canShowReturn = hasUnreturned && statusNorm == 'DELIVERED';

            return RefreshIndicator(
              onRefresh: () async => context.read<OrderBloc>().add(
                OrderDetailRequested(widget.orderId),
              ),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OrderDetailHeaderCard(order: order),
                    const SizedBox(height: 16),
                    StoreOrderTimelineStepper(status: order.displayStatus),
                    const SizedBox(height: 16),
                    OrderDetailItemsCard(items: order.items),
                    const SizedBox(height: 16),
                    OrderDetailPricingCard(order: order),
                    const SizedBox(height: 16),
                    OrderDetailAddressCard(
                      address: order.shippingAddress,
                      deliveryType: order.deliveryType,
                    ),
                    if (order.deliveryType.toUpperCase() != 'DIGITAL' &&
                        isNotEnded &&
                        order.deliveryPartner != null) ...[
                      const SizedBox(height: 16),
                      OrderDetailDeliveryPartnerCard(
                        deliveryPartner: order.deliveryPartner,
                        isPhysical: true,
                      ),
                    ],
                    if (isReturnRequested) ...[
                      const SizedBox(height: 16),
                      ReturnRequestedCard(
                        status: activeReturn,
                        returnNumber: order.returnNumber,
                        productName: order.returnProductName,
                        refundCoins: order.returnRefundCoins,
                      ),
                    ],
                    if (canShowReturn) ...[
                      const SizedBox(height: 16),
                      OrderReturnButton(
                        onPressed: () => _confirmReturn(context),
                        isLoading: state.isSubmittingReturn,
                      ),
                    ],
                    // const SizedBox(height: 24),
                    // if (order.canTrack)
                    //   Container(
                    //     height: 48,
                    //     decoration: BoxDecoration(gradient: AppColor.brandGradient, borderRadius: BorderRadius.circular(14), boxShadow: [
                    //       BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4)),
                    //     ]),
                    //     child: ElevatedButton.icon(
                    //       onPressed: () => _showTracking(context, order),
                    //       icon: const Icon(Icons.location_on_outlined, size: 20, color: Colors.white),
                    //       label: const Text('Track Order Live', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
                    //       style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    //     ),
                    //   ),
                    if (statusNorm == 'DELIVERED') ...[
                      const SizedBox(height: 12),
                      OrderPackingSlipButton(order: order),
                    ],
                    if (order.canCancel) ...[
                      const SizedBox(height: 12),
                      OrderCancelButton(
                        onPressed: () => _confirmCancel(context),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
