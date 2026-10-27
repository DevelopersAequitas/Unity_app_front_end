import 'package:equatable/equatable.dart';

class AdvertiserPaymentOrderEntity extends Equatable {
  final String paymentId;
  final String orderId;
  final num amount;
  final String currency;
  final String keyId;
  final String companyName;

  final String description;
  final String? prefillName;
  final String? prefillEmail;
  final String? prefillContact;

  const AdvertiserPaymentOrderEntity({
    required this.paymentId,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
    required this.companyName,
    this.description = 'Brand Partner Activation',
    this.prefillName,
    this.prefillEmail,
    this.prefillContact,
  });

  @override
  List<Object?> get props => [
    paymentId,
    orderId,
    amount,
    currency,
    keyId,
    companyName,
    description,
    prefillName,
    prefillEmail,
    prefillContact,
  ];
}
