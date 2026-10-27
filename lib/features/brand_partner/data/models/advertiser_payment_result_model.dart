import '../../domain/entities/advertiser_payment_result_entity.dart';

class AdvertiserPaymentResultModel {
  final String paymentStatus;
  final String subscriptionStatus;
  final String? brandPartnerId;
  final String publicationStatus;
  final String? validFrom;
  final String? validTo;

  const AdvertiserPaymentResultModel({
    required this.paymentStatus,
    required this.subscriptionStatus,
    this.brandPartnerId,
    required this.publicationStatus,
    this.validFrom,
    this.validTo,
  });

  factory AdvertiserPaymentResultModel.fromJson(Map<String, dynamic> json) {
    return AdvertiserPaymentResultModel(
      paymentStatus: json['payment_status']?.toString() ?? 'captured',
      subscriptionStatus: json['subscription_status']?.toString() ?? 'active',
      brandPartnerId: json['brand_partner_id']?.toString(),
      publicationStatus: json['publication_status']?.toString() ?? 'published',
      validFrom: json['valid_from']?.toString(),
      validTo: json['valid_to']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'payment_status': paymentStatus,
    'subscription_status': subscriptionStatus,
    'brand_partner_id': brandPartnerId,
    'publication_status': publicationStatus,
    'valid_from': validFrom,
    'valid_to': validTo,
  };

  AdvertiserPaymentResultEntity toEntity() => AdvertiserPaymentResultEntity(
    paymentStatus: paymentStatus,
    subscriptionStatus: subscriptionStatus,
    brandPartnerId: brandPartnerId,
    publicationStatus: publicationStatus,
    validFrom: validFrom,
    validTo: validTo,
  );
}
