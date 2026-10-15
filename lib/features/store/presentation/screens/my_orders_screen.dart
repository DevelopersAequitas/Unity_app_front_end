import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/store_order_entity.dart';
import '../bloc/order/order_bloc.dart';
import '../bloc/order/order_event.dart';
import '../bloc/order/order_state.dart';
import '../widgets/order_card.dart';
import '../widgets/order_filter_bar.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> with WidgetsBindingObserver {
  Timer? _pollTimer;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<OrderBloc>().add(const OrderListRequested());
    _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) context.read<OrderBloc>().add(const OrderListRequested(refresh: true));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<OrderBloc>().add(const OrderListRequested(refresh: true));
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  List<StoreOrderEntity> _filterOrders(List<StoreOrderEntity> orders) {
    if (_selectedFilter == 'All') return orders;
    return orders.where((order) {
      final norm = order.status.trim().toUpperCase().replaceAll('-', '_');
      if (_selectedFilter == 'Active') {
        return norm != 'DELIVERED' && norm != 'CANCELLED' && norm != 'FAILED' && norm != 'REFUNDED';
      }
      if (_selectedFilter == 'Delivered') return norm == 'DELIVERED';
      if (_selectedFilter == 'Cancelled') {
        return norm == 'CANCELLED' || norm == 'FAILED' || norm == 'REFUNDED' || norm == 'RETURNED';
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('My Orders', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
        backgroundColor: cardBg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state.status == OrderStatusState.loading && state.orders.isEmpty) {
            return _buildSkeleton(isDark);
          }

          if (state.status == OrderStatusState.failure && state.orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColor.error),
                    const SizedBox(height: 12),
                    Text(state.errorMessage ?? 'Failed to load order history', textAlign: TextAlign.center, style: TextStyle(color: textPrimary, fontSize: 14)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<OrderBloc>().add(const OrderListRequested()),
                      style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state.orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle, shape: BoxShape.circle),
                      child: Icon(Icons.inventory_2_outlined, size: 40, color: textSec),
                    ),
                    const SizedBox(height: 20),
                    Text('No Orders Yet', style: AppTypography.titleMedium.copyWith(color: textPrimary)),
                    const SizedBox(height: 8),
                    Text('Your redeemed merchandise orders will appear here. Start shopping with your Unity Coins!', textAlign: TextAlign.center, style: AppTypography.bodySmall.copyWith(color: textSec, height: 1.4)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.productList),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: Text('Explore Peers Store', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500, color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
                    ),
                  ],
                ),
              ),
            );
          }

          final filtered = _filterOrders(state.orders);

          return Column(
            children: [
              OrderFilterBar(selectedFilter: _selectedFilter, onFilterSelected: (f) => setState(() => _selectedFilter = f)),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => context.read<OrderBloc>().add(const OrderListRequested(refresh: true)),
                  child: filtered.isEmpty
                      ? Center(child: Text('No $_selectedFilter orders found', style: TextStyle(color: textSec, fontSize: 13)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final order = filtered[index];
                            return OrderCard(
                              order: order,
                              onTap: () async {
                                _pollTimer?.cancel();
                                final bloc = context.read<OrderBloc>();
                                await Navigator.of(context).pushNamed(AppRoutes.orderDetail, arguments: order);
                                if (mounted) {
                                  bloc.add(const OrderListRequested(refresh: true));
                                  _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) {
                                    if (mounted) context.read<OrderBloc>().add(const OrderListRequested(refresh: true));
                                  });
                                }
                              },
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkeleton(bool isDark) {
    final skeletonColor = isDark ? AppColor.darkBorder.withValues(alpha: 0.3) : AppColor.lightBorder.withValues(alpha: 0.5);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(3, (index) => Container(height: 110, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: skeletonColor, borderRadius: BorderRadius.circular(16)))),
      ),
    );
  }
}
