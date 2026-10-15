import 'package:equatable/equatable.dart';
import 'store_address_entity.dart';
import 'store_delivery_partner_entity.dart';

class StoreOrderItemEntity extends Equatable {
  final String id;
  final String productId;
  final String productVariantId;
  final String productName;
  final String? variantName;
  final String? imageUrl;
  final int quantity;
  final int unitCoinPrice;
  final int totalCoins;
  final bool isReturnable;
  final String? returnStatus;

  const StoreOrderItemEntity({
    required this.id,
    required this.productId,
    required this.productVariantId,
    required this.productName,
    this.variantName,
    this.imageUrl,
    required this.quantity,
    required this.unitCoinPrice,
    required this.totalCoins,
    this.isReturnable = true,
    this.returnStatus,
  });

  StoreOrderItemEntity copyWith({
    String? id,
    String? productId,
    String? productVariantId,
    String? productName,
    String? variantName,
    String? imageUrl,
    int? quantity,
    int? unitCoinPrice,
    int? totalCoins,
    bool? isReturnable,
    String? returnStatus,
  }) {
    return StoreOrderItemEntity(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      productName: productName ?? this.productName,
      variantName: variantName ?? this.variantName,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
      unitCoinPrice: unitCoinPrice ?? this.unitCoinPrice,
      totalCoins: totalCoins ?? this.totalCoins,
      isReturnable: isReturnable ?? this.isReturnable,
      returnStatus: returnStatus ?? this.returnStatus,
    );
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        productVariantId,
        productName,
        variantName,
        imageUrl,
        quantity,
        unitCoinPrice,
        totalCoins,
        isReturnable,
        returnStatus,
      ];
}

class StoreOrderEntity extends Equatable {
  final String id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String deliveryType;
  final int subtotalCoins;
  final int deliveryChargeCoins;
  final int discountCoins;
  final int totalCoinsPaid;
  final int earnedCoinsDebited;
  final int bonusCoinsDebited;
  final DateTime? createdAt;
  final StoreAddressEntity? shippingAddress;
  final StoreDeliveryPartnerEntity? deliveryPartner;
  final List<StoreOrderItemEntity> items;
  final bool canCancel;
  final bool canTrack;
  final bool canReturn;
  final String? returnStatus;
  final String? returnNumber;
  final String? returnOrderItemId;
  final String? returnProductName;
  final int? returnRefundCoins;
  final String? slipUrl;
  final bool canDownloadSlip;

  String get displayStatus {
    if (returnStatus != null) {
      final retUpper = returnStatus!.toUpperCase();
      if (retUpper == 'COMPLETED' || retUpper == 'REFUNDED') return 'REFUNDED';
      if (retUpper == 'REJECTED' || retUpper == 'DECLINED') return 'RETURN_DECLINED';
      if (retUpper.contains('RETURN')) return returnStatus!;
      return 'RETURN_$retUpper';
    }
    return status;
  }

  const StoreOrderEntity({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.deliveryType,
    required this.subtotalCoins,
    required this.deliveryChargeCoins,
    required this.discountCoins,
    required this.totalCoinsPaid,
    required this.earnedCoinsDebited,
    required this.bonusCoinsDebited,
    this.createdAt,
    this.shippingAddress,
    this.deliveryPartner,
    required this.items,
    this.canCancel = false,
    this.canTrack = true,
    this.canReturn = false,
    this.returnStatus,
    this.returnNumber,
    this.returnOrderItemId,
    this.returnProductName,
    this.returnRefundCoins,
    this.slipUrl,
    this.canDownloadSlip = false,
  });

  StoreOrderEntity copyWith({
    String? status,
    bool? canCancel,
    bool? canTrack,
    bool? canReturn,
    String? returnStatus,
    String? returnNumber,
    String? returnOrderItemId,
    String? returnProductName,
    int? returnRefundCoins,
    String? slipUrl,
    bool? canDownloadSlip,
  }) {
    return StoreOrderEntity(
      id: id,
      orderNumber: orderNumber,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      deliveryType: deliveryType,
      subtotalCoins: subtotalCoins,
      deliveryChargeCoins: deliveryChargeCoins,
      discountCoins: discountCoins,
      totalCoinsPaid: totalCoinsPaid,
      earnedCoinsDebited: earnedCoinsDebited,
      bonusCoinsDebited: bonusCoinsDebited,
      createdAt: createdAt,
      shippingAddress: shippingAddress,
      deliveryPartner: deliveryPartner,
      items: items,
      canCancel: canCancel ?? this.canCancel,
      canTrack: canTrack ?? this.canTrack,
      canReturn: canReturn ?? this.canReturn,
      returnStatus: returnStatus ?? this.returnStatus,
      returnNumber: returnNumber ?? this.returnNumber,
      returnOrderItemId: returnOrderItemId ?? this.returnOrderItemId,
      returnProductName: returnProductName ?? this.returnProductName,
      returnRefundCoins: returnRefundCoins ?? this.returnRefundCoins,
      slipUrl: slipUrl ?? this.slipUrl,
      canDownloadSlip: canDownloadSlip ?? this.canDownloadSlip,
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        status,
        paymentStatus,
        deliveryType,
        subtotalCoins,
        deliveryChargeCoins,
        discountCoins,
        totalCoinsPaid,
        earnedCoinsDebited,
        bonusCoinsDebited,
        createdAt,
        shippingAddress,
        deliveryPartner,
        items,
        canCancel,
        canTrack,
        canReturn,
        returnStatus,
        returnNumber,
        returnOrderItemId,
        returnProductName,
        returnRefundCoins,
        slipUrl,
        canDownloadSlip,
      ];
}
