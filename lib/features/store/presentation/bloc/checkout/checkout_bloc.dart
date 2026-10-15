import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/create_address_usecase.dart';
import '../../../domain/usecases/create_checkout_quote_usecase.dart';
import '../../../domain/usecases/get_addresses_usecase.dart';
import '../../../domain/usecases/get_pickup_points_usecase.dart';
import '../../../domain/usecases/place_order_usecase.dart';
import '../../../domain/usecases/send_checkout_otp_usecase.dart';
import '../../../domain/usecases/verify_checkout_otp_usecase.dart';
import 'checkout_event.dart';
import 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final GetAddressesUseCase getAddressesUseCase;
  final CreateAddressUseCase createAddressUseCase;
  final GetPickupPointsUseCase getPickupPointsUseCase;
  final CreateCheckoutQuoteUseCase createCheckoutQuoteUseCase;
  final SendCheckoutOtpUseCase sendCheckoutOtpUseCase;
  final VerifyCheckoutOtpUseCase verifyCheckoutOtpUseCase;
  final PlaceOrderUseCase placeOrderUseCase;

  CheckoutBloc({
    required this.getAddressesUseCase,
    required this.createAddressUseCase,
    required this.getPickupPointsUseCase,
    required this.createCheckoutQuoteUseCase,
    required this.sendCheckoutOtpUseCase,
    required this.verifyCheckoutOtpUseCase,
    required this.placeOrderUseCase,
  }) : super(const CheckoutState()) {
    on<CheckoutInitRequested>(_onInit);
    on<CheckoutDeliveryTypeChanged>(_onTypeChanged);
    on<CheckoutAddressSelected>((e, emit) {
      emit(state.copyWith(selectedAddressId: e.addressId));
      add(const CheckoutQuoteRequested());
    });
    on<CheckoutAddressAdded>(_onAddressAdded);
    on<CheckoutPickupPointSelected>((e, emit) {
      emit(state.copyWith(selectedPickupPointId: e.pickupPointId));
      add(const CheckoutQuoteRequested());
    });
    on<CheckoutQuoteRequested>(_onQuoteRequested);
    on<CheckoutOtpSendRequested>(_onOtpSend);
    on<CheckoutOtpVerifyRequested>(_onOtpVerify);
    on<CheckoutPlaceOrderRequested>(_onPlaceOrder);
  }

  Future<void> _onInit(CheckoutInitRequested e, Emitter<CheckoutState> emit) async {
    emit(state.copyWith(status: CheckoutStatus.loading));
    try {
      final addresses = await getAddressesUseCase();
      final pickups = await getPickupPointsUseCase();
      final sel = addresses.where((a) => a.isDefault).firstOrNull ?? addresses.firstOrNull;
      emit(state.copyWith(
        status: CheckoutStatus.ready,
        addresses: addresses,
        selectedAddressId: sel?.id,
        pickupPoints: pickups,
        selectedPickupPointId: pickups.firstOrNull?.id,
      ));
      add(const CheckoutQuoteRequested());
    } catch (e) {
      emit(state.copyWith(status: CheckoutStatus.failure, errorMessage: e.toString()));
    }
  }

  void _onTypeChanged(CheckoutDeliveryTypeChanged e, Emitter<CheckoutState> emit) {
    emit(state.copyWith(deliveryType: e.deliveryType));
    add(const CheckoutQuoteRequested());
  }

  Future<void> _onAddressAdded(CheckoutAddressAdded e, Emitter<CheckoutState> emit) async {
    try {
      final created = await createAddressUseCase(e.address);
      emit(state.copyWith(addresses: [...state.addresses, created], selectedAddressId: created.id));
      add(const CheckoutQuoteRequested());
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onQuoteRequested(CheckoutQuoteRequested e, Emitter<CheckoutState> emit) async {
    if ((state.deliveryType == 'DELIVERY' && state.selectedAddressId == null) ||
        (state.deliveryType == 'PICKUP' && state.selectedPickupPointId == null)) {
      emit(state.copyWith(isQuoteLoading: false));
      return;
    }
    emit(state.copyWith(isQuoteLoading: true));
    try {
      final quote = await createCheckoutQuoteUseCase(
        deliveryType: state.deliveryType,
        addressId: state.deliveryType == 'DELIVERY' ? state.selectedAddressId : null,
        pickupPointId: state.deliveryType == 'PICKUP' ? state.selectedPickupPointId : null,
      );
      emit(state.copyWith(quote: quote, isQuoteLoading: false));
    } catch (e) {
      final msg = e.toString().replaceFirst('ApiException: ', '').replaceFirst('Exception: ', '');
      emit(state.copyWith(isQuoteLoading: false, errorMessage: msg));
    }
  }

  Future<void> _onOtpSend(CheckoutOtpSendRequested e, Emitter<CheckoutState> emit) async {
    if (state.quote == null) return;
    try {
      final res = await sendCheckoutOtpUseCase(state.quote!.quoteId);
      emit(state.copyWith(otpSent: true, otpChallengeId: res['challenge_id']?.toString(), phoneHint: res['phone_hint']?.toString()));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onOtpVerify(CheckoutOtpVerifyRequested e, Emitter<CheckoutState> emit) async {
    if (state.otpChallengeId == null) return;
    try {
      final token = await verifyCheckoutOtpUseCase(state.otpChallengeId!, e.otp);
      emit(state.copyWith(otpVerified: true, verificationToken: token));
      add(const CheckoutPlaceOrderRequested());
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onPlaceOrder(CheckoutPlaceOrderRequested e, Emitter<CheckoutState> emit) async {
    if (state.quote == null) return;
    if (state.quote!.otpRequired && !state.otpVerified) {
      add(const CheckoutOtpSendRequested());
      return;
    }
    emit(state.copyWith(status: CheckoutStatus.placingOrder));
    try {
      final order = await placeOrderUseCase(
        quoteId: state.quote!.quoteId,
        quoteToken: state.quote!.quoteToken,
        deliveryType: state.deliveryType,
        addressId: state.deliveryType == 'DELIVERY' ? state.selectedAddressId : null,
        pickupPointId: state.deliveryType == 'PICKUP' ? state.selectedPickupPointId : null,
        verificationToken: state.verificationToken,
      );
      emit(state.copyWith(status: CheckoutStatus.success, placedOrder: order));
    } catch (e) {
      emit(state.copyWith(status: CheckoutStatus.failure, errorMessage: e.toString()));
    }
  }
}
