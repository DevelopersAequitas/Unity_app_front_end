import 'package:equatable/equatable.dart';

class CirclePaymentOrderEntity extends Equatable {
  final String orderId;
  final num amount;
  final String currency;
  final String keyId;

  const CirclePaymentOrderEntity({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
  });

  @override
  List<Object?> get props => [orderId, amount, currency, keyId];
}
