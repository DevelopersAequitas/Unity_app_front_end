import 'package:equatable/equatable.dart';

class AdvertiserPaymentResultEntity extends Equatable {
  final String paymentStatus;
  final String subscriptionStatus;
  final String? brandPartnerId;
  final String publicationStatus;
  final String? validFrom;
  final String? validTo;

  const AdvertiserPaymentResultEntity({
    required this.paymentStatus,
    required this.subscriptionStatus,
    this.brandPartnerId,
    required this.publicationStatus,
    this.validFrom,
    this.validTo,
  });

  @override
  List<Object?> get props => [
    paymentStatus,
    subscriptionStatus,
    brandPartnerId,
    publicationStatus,
    validFrom,
    validTo,
  ];
}
