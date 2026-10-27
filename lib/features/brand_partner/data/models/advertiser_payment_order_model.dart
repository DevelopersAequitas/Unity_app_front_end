import '../../domain/entities/advertiser_payment_order_entity.dart';

class AdvertiserPaymentOrderModel {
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

  const AdvertiserPaymentOrderModel({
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

  factory AdvertiserPaymentOrderModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    final order = (data['order'] is Map<String, dynamic>)
        ? data['order'] as Map<String, dynamic>
        : null;
    final rzp = (data['razorpay'] is Map<String, dynamic>)
        ? data['razorpay'] as Map<String, dynamic>
        : null;

    final orderId = (order?['id'] ??
            order?['order_id'] ??
            rzp?['order_id'] ??
            rzp?['id'] ??
            data['razorpay_order_id'] ??
            data['order_id'] ??
            data['id'] ??
            '')
        .toString();

    final keyId = (data['checkout_key_id'] ??
            data['key_id'] ??
            data['key'] ??
            order?['key_id'] ??
            order?['key'] ??
            rzp?['key_id'] ??
            rzp?['key'] ??
            data['razorpay_key_id'] ??
            data['razorpay_key'] ??
            '')
        .toString();

    final paymentId = (data['payment_id'] ??
            (data['payment'] is Map ? data['payment']['id'] : null) ??
            data['id'] ??
            orderId)
        .toString();

    final rawAmount = (order?['amount'] ??
            rzp?['amount'] ??
            data['amount'] as num?) ??
        500000;
    final num amount =
        (rawAmount > 0 && rawAmount <= 50000) ? (rawAmount * 100) : rawAmount;

    final currency = (order?['currency'] ??
            rzp?['currency'] ??
            data['currency'] ??
            'INR')
        .toString();
    final companyName = (data['business_name'] ??
            data['company_name'] ??
            (data['company'] is Map ? data['company']['company_name'] : null) ??
            'Peers Global Unity')
        .toString();

    final description = (data['description'] ??
            'Advertiser Subscription Activation')
        .toString();

    final prefill = (data['prefill'] is Map<String, dynamic>)
        ? data['prefill'] as Map<String, dynamic>
        : (data['prefill'] is Map ? Map<String, dynamic>.from(data['prefill'] as Map) : null);

    return AdvertiserPaymentOrderModel(
      paymentId: paymentId,
      orderId: orderId,
      amount: amount,
      currency: currency,
      keyId: keyId,
      companyName: companyName,
      description: description,
      prefillName: prefill?['name']?.toString(),
      prefillEmail: prefill?['email']?.toString(),
      prefillContact: prefill?['contact']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'payment_id': paymentId,
    'order_id': orderId,
    'amount': amount,
    'currency': currency,
    'key_id': keyId,
    'company_name': companyName,
    'description': description,
    'prefill_name': prefillName,
    'prefill_email': prefillEmail,
    'prefill_contact': prefillContact,
  };

  AdvertiserPaymentOrderEntity toEntity() => AdvertiserPaymentOrderEntity(
    paymentId: paymentId,
    orderId: orderId,
    amount: amount,
    currency: currency,
    keyId: keyId,
    companyName: companyName,
    description: description,
    prefillName: prefillName,
    prefillEmail: prefillEmail,
    prefillContact: prefillContact,
  );
}
