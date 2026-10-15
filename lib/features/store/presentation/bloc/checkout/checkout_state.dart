import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_address_entity.dart';
import '../../../domain/entities/store_order_entity.dart';
import '../../../domain/entities/store_pickup_point_entity.dart';
import '../../../domain/entities/store_quote_entity.dart';

enum CheckoutStatus { initial, loading, ready, quoting, placingOrder, success, failure }

class CheckoutState extends Equatable {
  final CheckoutStatus status;
  final String deliveryType; // 'DELIVERY' or 'PICKUP'
  final List<StoreAddressEntity> addresses;
  final String? selectedAddressId;
  final List<StorePickupPointEntity> pickupPoints;
  final String? selectedPickupPointId;
  final StoreQuoteEntity? quote;
  final bool isQuoteLoading;
  final String? otpChallengeId;
  final String? phoneHint;
  final bool otpSent;
  final bool otpVerified;
  final String? verificationToken;
  final StoreOrderEntity? placedOrder;
  final String? errorMessage;

  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.deliveryType = 'DELIVERY',
    this.addresses = const [],
    this.selectedAddressId,
    this.pickupPoints = const [],
    this.selectedPickupPointId,
    this.quote,
    this.isQuoteLoading = false,
    this.otpChallengeId,
    this.phoneHint,
    this.otpSent = false,
    this.otpVerified = false,
    this.verificationToken,
    this.placedOrder,
    this.errorMessage,
  });

  StoreAddressEntity? get selectedAddress {
    try {
      return addresses.firstWhere((a) => a.id == selectedAddressId);
    } catch (_) {
      return addresses.isNotEmpty ? addresses.first : null;
    }
  }

  StorePickupPointEntity? get selectedPickupPoint {
    try {
      return pickupPoints.firstWhere((p) => p.id == selectedPickupPointId);
    } catch (_) {
      return pickupPoints.isNotEmpty ? pickupPoints.first : null;
    }
  }

  CheckoutState copyWith({
    CheckoutStatus? status,
    String? deliveryType,
    List<StoreAddressEntity>? addresses,
    String? selectedAddressId,
    List<StorePickupPointEntity>? pickupPoints,
    String? selectedPickupPointId,
    StoreQuoteEntity? quote,
    bool? isQuoteLoading,
    String? otpChallengeId,
    String? phoneHint,
    bool? otpSent,
    bool? otpVerified,
    String? verificationToken,
    StoreOrderEntity? placedOrder,
    String? errorMessage,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      deliveryType: deliveryType ?? this.deliveryType,
      addresses: addresses ?? this.addresses,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      pickupPoints: pickupPoints ?? this.pickupPoints,
      selectedPickupPointId: selectedPickupPointId ?? this.selectedPickupPointId,
      quote: quote ?? this.quote,
      isQuoteLoading: isQuoteLoading ?? this.isQuoteLoading,
      otpChallengeId: otpChallengeId ?? this.otpChallengeId,
      phoneHint: phoneHint ?? this.phoneHint,
      otpSent: otpSent ?? this.otpSent,
      otpVerified: otpVerified ?? this.otpVerified,
      verificationToken: verificationToken ?? this.verificationToken,
      placedOrder: placedOrder ?? this.placedOrder,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        deliveryType,
        addresses,
        selectedAddressId,
        pickupPoints,
        selectedPickupPointId,
        quote,
        isQuoteLoading,
        otpChallengeId,
        phoneHint,
        otpSent,
        otpVerified,
        verificationToken,
        placedOrder,
        errorMessage,
      ];
}
