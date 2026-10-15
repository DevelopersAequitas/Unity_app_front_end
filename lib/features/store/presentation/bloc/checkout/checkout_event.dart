import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_address_entity.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

class CheckoutInitRequested extends CheckoutEvent {
  const CheckoutInitRequested();
}

class CheckoutDeliveryTypeChanged extends CheckoutEvent {
  final String deliveryType; // 'DELIVERY' or 'PICKUP'

  const CheckoutDeliveryTypeChanged(this.deliveryType);

  @override
  List<Object?> get props => [deliveryType];
}

class CheckoutAddressSelected extends CheckoutEvent {
  final String addressId;

  const CheckoutAddressSelected(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class CheckoutAddressAdded extends CheckoutEvent {
  final StoreAddressEntity address;

  const CheckoutAddressAdded(this.address);

  @override
  List<Object?> get props => [address];
}

class CheckoutPickupPointSelected extends CheckoutEvent {
  final String pickupPointId;

  const CheckoutPickupPointSelected(this.pickupPointId);

  @override
  List<Object?> get props => [pickupPointId];
}

class CheckoutQuoteRequested extends CheckoutEvent {
  const CheckoutQuoteRequested();
}

class CheckoutOtpSendRequested extends CheckoutEvent {
  const CheckoutOtpSendRequested();
}

class CheckoutOtpVerifyRequested extends CheckoutEvent {
  final String otp;

  const CheckoutOtpVerifyRequested(this.otp);

  @override
  List<Object?> get props => [otp];
}

class CheckoutPlaceOrderRequested extends CheckoutEvent {
  const CheckoutPlaceOrderRequested();
}
