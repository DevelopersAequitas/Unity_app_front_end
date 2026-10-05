import '../../domain/entities/circle_payment_order_entity.dart';

class CirclePaymentOrderModel extends CirclePaymentOrderEntity {
  const CirclePaymentOrderModel({
    required super.orderId,
    required super.amount,
    required super.currency,
    required super.keyId,
  });

  factory CirclePaymentOrderModel.fromJson(Map<String, dynamic> json) {
    return CirclePaymentOrderModel(
      orderId: (json['order_id'] ?? json['orderId'] ?? '').toString(),
      amount: num.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      currency: (json['currency'] ?? 'INR').toString(),
      keyId: (json['key_id'] ?? json['key'] ?? '').toString(),
    );
  }
}
