import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/features/store/domain/entities/store_cart_entity.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/location_picker_sheet.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/checkout/checkout_bloc.dart';
import '../bloc/checkout/checkout_event.dart';
import '../bloc/checkout/checkout_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../bloc/store_home/store_home_event.dart';
import '../widgets/add_address_sheet.dart';
import '../widgets/checkout_delivery_selector.dart';
import '../widgets/checkout_otp_dialog.dart';
import '../widgets/checkout_quote_summary.dart';
import '../widgets/digital_membership_checkout_view.dart';
import '../widgets/insufficient_coins_dialog.dart';
import '../widgets/store_skeleton_loader.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isMembershipMode = false;
  StoreCartItemEntity? _initialMembershipItem;

  @override
  void initState() {
    super.initState();
    final cart = context.read<CartBloc>().state.cart;
    _isMembershipMode = cart?.isMembershipOnly ?? false;
    _initialMembershipItem = cart?.membershipItem;
    if (!_isMembershipMode) {
      context.read<CheckoutBloc>().add(const CheckoutInitRequested());
    }
  }

  void _showAddAddressSheet(BuildContext context, {LocationPickerResult? initialLocation}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddAddressSheet(
        initialLocation: initialLocation,
        onSaved: (addr) => context.read<CheckoutBloc>().add(CheckoutAddressAdded(addr)),
      ),
    );
  }

  Future<void> _pickOnMapAndAddAddress() async {
    final loc = await LocationPickerSheet.show(context);
    if (!mounted || loc == null) return;
    _showAddAddressSheet(context, initialLocation: loc);
  }

  void _showOtpDialog(BuildContext context, String? phoneHint) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => CheckoutOtpDialog(
        phoneHint: phoneHint,
        onVerify: (otp) { Navigator.of(context).pop(); context.read<CheckoutBloc>().add(CheckoutOtpVerifyRequested(otp)); },
        onResend: () => context.read<CheckoutBloc>().add(const CheckoutOtpSendRequested()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightScaffoldBg;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return BlocListener<CheckoutBloc, CheckoutState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          final err = state.errorMessage!;
          final lower = err.toLowerCase();
          if (lower.contains('insufficient') || lower.contains('balance') || lower.contains('not enough') || lower.contains('shortfall') || lower.contains('coin')) {
            InsufficientCoinsDialog.show(context, message: err, shortfall: state.quote?.coinShortfall);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
          }
        }
        if (state.otpSent && !state.otpVerified) {
          _showOtpDialog(context, state.phoneHint);
        }
        if (state.status == CheckoutStatus.success && state.placedOrder != null) {
          context.read<CartBloc>().add(const CartClearRequested());
          context.read<StoreHomeBloc>().add(const StoreHomeRefreshRequested());
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.orderSuccess,
            (route) => route.settings.name == AppRoutes.storeHome || route.isFirst,
            arguments: state.placedOrder,
          );
        }
      },
      child: Builder(
        builder: (context) {
          final isMembership = _isMembershipMode && _initialMembershipItem != null;

          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              title: Text(isMembership ? 'Membership Renewal' : 'Checkout', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500, color: textPrimary)),
              backgroundColor: cardBg,
              centerTitle: true,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: textPrimary),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: borderColor),
              ),
            ),
            body: isMembership
                ? DigitalMembershipCheckoutView(membershipItem: _initialMembershipItem!)
                : BlocBuilder<CheckoutBloc, CheckoutState>(
              builder: (context, state) {
                if (state.status == CheckoutStatus.loading && state.addresses.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: StoreSkeletonLoader(),
                  );
                }

            if (state.status == CheckoutStatus.failure && state.quote == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 40, color: AppColor.error),
                    const SizedBox(height: 12),
                    Text(state.errorMessage ?? 'Unable to prepare checkout'),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: () => context.read<CheckoutBloc>().add(const CheckoutInitRequested()), child: const Text('Retry')),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CheckoutDeliverySelector(
                    deliveryType: state.deliveryType,
                    onTypeChanged: (t) => context.read<CheckoutBloc>().add(CheckoutDeliveryTypeChanged(t)),
                    addresses: state.addresses,
                    selectedAddressId: state.selectedAddressId,
                    onAddressSelected: (id) => context.read<CheckoutBloc>().add(CheckoutAddressSelected(id)),
                    onAddAddress: () => _showAddAddressSheet(context),
                    onSelectOnMap: _pickOnMapAndAddAddress,
                    pickupPoints: state.pickupPoints,
                    selectedPickupPointId: state.selectedPickupPointId,
                    onPickupSelected: (id) => context.read<CheckoutBloc>().add(CheckoutPickupPointSelected(id)),
                  ),
                  const SizedBox(height: 16),
                  if (state.isQuoteLoading)
                    const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                  else if (state.quote != null)
                    CheckoutQuoteSummary(
                      quote: state.quote!,
                      isPlacing: state.status == CheckoutStatus.placingOrder,
                      onConfirm: () => context.read<CheckoutBloc>().add(const CheckoutPlaceOrderRequested()),
                    )
                  else if (state.deliveryType == 'DELIVERY' && state.addresses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      child: Center(
                        child: Text('Please add a delivery address above to calculate shipping quote.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color)),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
    }));
  }
}
