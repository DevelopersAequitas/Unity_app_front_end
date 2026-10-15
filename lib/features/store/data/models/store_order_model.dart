import 'dart:convert';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_order_entity.dart';
import 'store_address_model.dart';
import 'store_delivery_partner_model.dart';

class StoreOrderItemModel {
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

  const StoreOrderItemModel({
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

  StoreOrderItemModel copyWith({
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
    return StoreOrderItemModel(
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

  static String formatProductDisplayName(dynamic raw) {
    if (raw == null) return 'Merchandise Item';
    if (raw is Map) {
      final name =
          raw['product_name'] ?? raw['name'] ?? raw['title'] ?? raw['en'];
      if (name != null) return formatProductDisplayName(name);
    }
    final str = raw.toString().trim();
    if (str.isEmpty) return 'Merchandise Item';
    if (str.startsWith('{') && str.endsWith('}')) {
      try {
        final decoded = jsonDecode(str);
        if (decoded is Map) {
          final name =
              decoded['product_name'] ??
              decoded['name'] ??
              decoded['title'] ??
              decoded['en'];
          if (name != null) return formatProductDisplayName(name);
        }
      } catch (_) {}
      final titleMatch = RegExp(
        r'(?:title|name|product_name):\s*([^,}]+)',
      ).firstMatch(str);
      if (titleMatch != null) return titleMatch.group(1)!.trim();
    }
    return str;
  }

  static String? formatVariantDisplay(dynamic raw) {
    if (raw == null) return null;
    Map<String, dynamic>? data;

    if (raw is Map) {
      data = Map<String, dynamic>.from(raw);
    } else {
      final str = raw.toString().trim();
      if (str.isEmpty) return null;
      if (str.startsWith('{') && str.endsWith('}')) {
        try {
          final decoded = jsonDecode(str);
          if (decoded is Map) data = Map<String, dynamic>.from(decoded);
        } catch (_) {}
        if (data == null && str.contains(':')) {
          final inner = str.substring(1, str.length - 1);
          final parts = inner.split(',');
          final parsed = <String, dynamic>{};
          for (final p in parts) {
            final idx = p.indexOf(':');
            if (idx != -1) {
              parsed[p.substring(0, idx).trim()] = p.substring(idx + 1).trim();
            }
          }
          if (parsed.isNotEmpty) data = parsed;
        }
      } else if (!str.startsWith('{') && !str.startsWith('[')) {
        return str;
      }
    }

    if (data != null) {
      for (final key in [
        'title',
        'name',
        'variant_name',
        'label',
        'display_name',
      ]) {
        final val = data[key]?.toString().trim();
        if (val != null && val.isNotEmpty && !val.startsWith('{')) {
          return val;
        }
      }

      if (data['attributes'] is Map) {
        data = Map<String, dynamic>.from(data['attributes'] as Map);
      } else if (data['options'] is Map) {
        data = Map<String, dynamic>.from(data['options'] as Map);
      }

      const ignored = {
        'id',
        'variant_id',
        'product_id',
        'order_id',
        'sku',
        'price',
        'coin_price',
        'unit_coin_price',
        'unit_price',
        'stock',
        'created_at',
        'updated_at',
        'deleted_at',
        'status',
        'is_active',
        'product',
      };

      final parts = <String>[];
      for (final entry in data.entries) {
        final k = entry.key.toString().toLowerCase().trim();
        if (ignored.contains(k)) continue;
        final v = entry.value?.toString().trim();
        if (v == null || v.isEmpty || v.startsWith('{') || v.startsWith('[')) {
          continue;
        }
        final cleanKey = entry.key.toString().replaceAll('_', ' ').trim();
        final titleKey = cleanKey.isNotEmpty
            ? '${cleanKey[0].toUpperCase()}${cleanKey.substring(1)}'
            : cleanKey;
        parts.add('$titleKey: $v');
      }

      if (parts.isNotEmpty) return parts.join(' • ');
    }

    final fallback = raw.toString().trim();
    return (fallback.isNotEmpty &&
            !fallback.startsWith('{') &&
            !fallback.startsWith('['))
        ? fallback
        : null;
  }

  factory StoreOrderItemModel.fromJson(Map<String, dynamic> json) {
    int firstPositive(List<dynamic> list) {
      for (final v in list) {
        if (v is num && v > 0) return v.toInt();
        if (v is String) {
          final p = int.tryParse(v);
          if (p != null && p > 0) return p;
        }
      }
      return 0;
    }

    final qty = firstPositive([json['quantity'], json['qty']]);
    final resolvedQty = qty > 0 ? qty : 1;

    final unitPrice = firstPositive([
      json['unit_coin_price'],
      json['coin_price'],
      json['unit_coins'],
      json['price'],
    ]);

    final total = firstPositive([
      json['total_coins'],
      json['total_item_coins'],
      json['coins'],
      json['total'],
    ]);

    final resolvedTotal = total > 0 ? total : (unitPrice * resolvedQty);

    final pName = formatProductDisplayName(
      json['product_name'] ??
          json['name'] ??
          json['title'] ??
          (json['product'] is Map
              ? (json['product']['title'] ?? json['product']['name'])
              : json['product']),
    );

    final vName = formatVariantDisplay(
      json['variant_name'] ??
          json['variant'] ??
          json['product_variant'] ??
          json['attributes'] ??
          json['variant_attributes'] ??
          json['options'],
    );

    String extractImg() {
      final keys = [
        'image_url', 'image', 'thumbnail_url', 'thumbnail',
        'cover_image', 'product_image', 'primary_image_url',
        'banner_url', 'photo_url', 'media_url',
      ];
      for (final k in keys) {
        final val = json[k];
        if (val is String && val.trim().isNotEmpty && !val.trim().startsWith('{')) return val.trim();
        if (val is Map) {
          final u = val['image_url'] ?? val['url'] ?? val['path'] ?? val['src'];
          if (u != null && u.toString().trim().isNotEmpty && !u.toString().trim().startsWith('{')) {
            return u.toString().trim();
          }
        }
      }
      final primary = json['primary_image'];
      if (primary is Map) {
        final u = primary['image_url'] ?? primary['url'] ?? primary['path'] ?? primary['src'];
        if (u != null && u.toString().trim().isNotEmpty && !u.toString().trim().startsWith('{')) {
          return u.toString().trim();
        }
      } else if (primary is String && primary.trim().isNotEmpty && !primary.trim().startsWith('{')) {
        return primary.trim();
      }

      final pMap = json['product'] is Map ? json['product'] as Map : null;
      if (pMap != null) {
        for (final k in keys) {
          final val = pMap[k];
          if (val is String && val.trim().isNotEmpty && !val.trim().startsWith('{')) return val.trim();
          if (val is Map) {
            final u = val['image_url'] ?? val['url'] ?? val['path'] ?? val['src'];
            if (u != null && u.toString().trim().isNotEmpty && !u.toString().trim().startsWith('{')) {
              return u.toString().trim();
            }
          }
        }
        final pPrimary = pMap['primary_image'];
        if (pPrimary is Map) {
          final u = pPrimary['image_url'] ?? pPrimary['url'] ?? pPrimary['path'];
          if (u != null && u.toString().trim().isNotEmpty && !u.toString().trim().startsWith('{')) {
            return u.toString().trim();
          }
        } else if (pPrimary is String && pPrimary.trim().isNotEmpty && !pPrimary.trim().startsWith('{')) {
          return pPrimary.trim();
        }
        final pImages = pMap['images'];
        if (pImages is List && pImages.isNotEmpty) {
          final first = pImages.first;
          if (first is Map) {
            final u = first['image_url'] ?? first['url'] ?? first['path'];
            if (u != null && u.toString().trim().isNotEmpty && !u.toString().trim().startsWith('{')) {
              return u.toString().trim();
            }
          } else if (first is String && first.trim().isNotEmpty && !first.trim().startsWith('{')) {
            return first.trim();
          }
        }
      }

      final vMap = (json['variant'] is Map
          ? json['variant']
          : (json['product_variant'] is Map ? json['product_variant'] : null)) as Map?;
      if (vMap != null) {
        for (final k in keys) {
          final val = vMap[k];
          if (val is String && val.trim().isNotEmpty && !val.trim().startsWith('{')) return val.trim();
          if (val is Map) {
            final u = val['image_url'] ?? val['url'] ?? val['path'];
            if (u != null && u.toString().trim().isNotEmpty && !u.toString().trim().startsWith('{')) {
              return u.toString().trim();
            }
          }
        }
      }
      return '';
    }

    final rawExtracted = extractImg();
    final resolvedImg = rawExtracted.isNotEmpty ? MediaUrlUtils.resolve(rawExtracted) : null;

    bool isTrue(dynamic v) {
      if (v == null) return false;
      if (v is bool) return v;
      if (v is num) return v == 1;
      final s = v.toString().trim().toLowerCase();
      return s == 'true' || s == '1' || s == 'yes';
    }

    bool isFalse(dynamic v) {
      if (v == null) return false;
      if (v is bool) return !v;
      if (v is num) return v == 0;
      final s = v.toString().trim().toLowerCase();
      return s == 'false' || s == '0' || s == 'no';
    }

    bool isNonReturnable = false;
    final productMap = json['product'] is Map ? json['product'] as Map : null;
    final variantMap = (json['variant'] is Map
        ? json['variant']
        : (json['product_variant'] is Map ? json['product_variant'] : null)) as Map?;
    final checkList = [json, productMap, variantMap];
    for (final c in checkList) {
      if (c is Map) {
        if (isTrue(c['customised']) ||
            isTrue(c['is_customized']) ||
            isTrue(c['is_customised']) ||
            isFalse(c['return_allowed']) ||
            isFalse(c['is_returnable']) ||
            isFalse(c['can_return'])) {
          isNonReturnable = true;
          break;
        }
        final dType = (c['delivery_type'] ?? c['type'])?.toString().toUpperCase();
        if (dType == 'DIGITAL') {
          isNonReturnable = true;
          break;
        }
      }
    }

    final rawItemId = json['id'] ??
        json['order_item_id'] ??
        json['item_id'] ??
        json['orderItemId'];
    final rawProdId = json['product_id'] ?? (productMap != null ? productMap['id'] : null);
    final rawVarId = json['product_variant_id'] ??
        json['variant_id'] ??
        (variantMap != null ? variantMap['id'] : null);

    final resolvedId = (rawItemId ?? rawVarId ?? rawProdId ?? '').toString().trim();

    final rawItemReturnStatus = json['return_status']?.toString() ??
        (json['status']?.toString().toUpperCase().contains('RETURN') == true
            ? json['status'].toString()
            : null);

    return StoreOrderItemModel(
      id: resolvedId,
      productId: (rawProdId ?? '').toString().trim(),
      productVariantId: (rawVarId ?? '').toString().trim(),
      productName: pName,
      variantName: vName,
      imageUrl: resolvedImg,
      quantity: resolvedQty,
      unitCoinPrice: unitPrice,
      totalCoins: resolvedTotal,
      isReturnable: !isNonReturnable,
      returnStatus: rawItemReturnStatus,
    );
  }

  StoreOrderItemEntity toEntity() {
    return StoreOrderItemEntity(
      id: id,
      productId: productId,
      productVariantId: productVariantId,
      productName: productName,
      variantName: variantName,
      imageUrl: imageUrl,
      quantity: quantity,
      unitCoinPrice: unitCoinPrice,
      totalCoins: totalCoins,
      isReturnable: isReturnable,
      returnStatus: returnStatus,
    );
  }
}

class StoreOrderModel {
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
  final StoreAddressModel? shippingAddress;
  final StoreDeliveryPartnerModel? deliveryPartner;
  final List<StoreOrderItemModel> items;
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

  const StoreOrderModel({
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

  factory StoreOrderModel.fromJson(Map<String, dynamic> json) {
    final rawFlags = json['action_flags'];
    final flags = rawFlags is Map
        ? Map<String, dynamic>.from(rawFlags)
        : <String, dynamic>{};
    dynamic rawItemsData =
        json['items'] ?? json['order_items'] ?? json['products'];
    if (rawItemsData is String) {
      final str = rawItemsData.trim();
      if (str.startsWith('[') && str.endsWith(']')) {
        try {
          rawItemsData = jsonDecode(str);
        } catch (_) {}
      }
    }
    final List rawItemsList = rawItemsData is List ? rawItemsData : [];
    final parsedItems = rawItemsList
        .map((element) {
          if (element is Map) {
            return StoreOrderItemModel.fromJson(
              Map<String, dynamic>.from(element),
            );
          } else if (element is String) {
            final str = element.trim();
            if (str.startsWith('{') && str.endsWith('}')) {
              try {
                final decoded = jsonDecode(str);
                if (decoded is Map) {
                  return StoreOrderItemModel.fromJson(
                    Map<String, dynamic>.from(decoded),
                  );
                }
              } catch (_) {}
            }
          }
          return null;
        })
        .whereType<StoreOrderItemModel>()
        .toList();

    final int itemsSubtotal = parsedItems.fold<int>(
      0,
      (sum, i) => sum + i.totalCoins,
    );

    int firstPositive(List<dynamic> list) {
      for (final v in list) {
        if (v is num && v > 0) return v.toInt();
        if (v is String) {
          final p = int.tryParse(v);
          if (p != null && p > 0) return p;
        }
      }
      return 0;
    }

    final int rawCoinsPaid = firstPositive([
      json['total_coins_paid'],
      json['total_coins'],
      json['total_paid_coins'],
      json['total_coins_payable'],
      json['total_amount_coins'],
      json['coins_paid'],
      json['coins'],
      json['total'],
    ]);

    final int rawSubtotal = firstPositive([
      json['subtotal_coins'],
      json['subtotal'],
      json['sub_total'],
      json['sub_total_coins'],
    ]);

    final int subtotal = rawSubtotal > 0
        ? rawSubtotal
        : (itemsSubtotal > 0 ? itemsSubtotal : rawCoinsPaid);

    final int deliveryCharge =
        (json['delivery_charge_coins'] as num?)?.toInt() ??
        (json['delivery_charge'] as num?)?.toInt() ??
        (json['shipping_fee_coins'] as num?)?.toInt() ??
        0;

    final int discount =
        (json['discount_coins'] as num?)?.toInt() ??
        (json['discount'] as num?)?.toInt() ??
        0;

    final int totalPaid = rawCoinsPaid > 0
        ? rawCoinsPaid
        : (itemsSubtotal > 0
              ? itemsSubtotal + deliveryCharge - discount
              : (subtotal > 0 ? subtotal + deliveryCharge - discount : 0));

    final rawAddr =
        json['shipping_address'] ?? json['address'] ?? json['shippingAddress'];
    final addressJson = rawAddr is Map
        ? Map<String, dynamic>.from(rawAddr)
        : null;

    final earnedDebited =
        (json['earned_coins_debited'] as num?)?.toInt() ??
        (json['earned_coins'] as num?)?.toInt() ??
        0;
    final bonusDebited =
        (json['bonus_coins_debited'] as num?)?.toInt() ??
        (json['bonus_coins'] as num?)?.toInt() ??
        0;

    final rawPartner = json['delivery_partner'] ??
        json['courier'] ??
        json['delivery_agent'] ??
        json['assigned_agent'] ??
        json['delivery_partner_details'];

    StoreDeliveryPartnerModel? deliveryPartnerModel;
    if (rawPartner is Map) {
      deliveryPartnerModel = StoreDeliveryPartnerModel.fromJson(
        Map<String, dynamic>.from(rawPartner),
      );
    } else {
      final personName = json['delivery_person_name']?.toString().trim();
      final personPhone = json['delivery_person_phone']?.toString().trim();
      final courierName = json['courier_name']?.toString().trim();
      final trackingNum = json['tracking_number']?.toString().trim();
      final hasData = (personName != null && personName.isNotEmpty) ||
          (personPhone != null && personPhone.isNotEmpty) ||
          (courierName != null && courierName.isNotEmpty) ||
          (trackingNum != null && trackingNum.isNotEmpty);

      if (hasData) {
        final orderStatus = (json['status']?.toString() ?? 'PLACED').toUpperCase();
        deliveryPartnerModel = StoreDeliveryPartnerModel(
          name: (personName != null && personName.isNotEmpty)
              ? personName
              : (courierName ?? 'Delivery Executive'),
          phone: personPhone ?? '',
          courierName: courierName ?? personName ?? 'Express Courier',
          trackingNumber: trackingNum,
          vehicleNumber: json['vehicle_number']?.toString().trim(),
          status: orderStatus == 'OUT_FOR_DELIVERY'
              ? 'Out for Delivery'
              : (orderStatus == 'DELIVERED' ? 'Delivered' : 'Assigned'),
          estimatedDelivery: json['estimated_delivery']?.toString(),
        );
      }
    }

    String? sanitizeString(dynamic val) {
      if (val == null) return null;
      final s = val.toString().trim();
      if (s.isEmpty ||
          s.toLowerCase() == 'null' ||
          s.toLowerCase() == 'false' ||
          s.toLowerCase() == 'none') {
        return null;
      }
      return s;
    }

    final rawStatus = json['status']?.toString() ?? 'PLACED';
    final statusUpper = rawStatus.toUpperCase();

    final returnReq = json['return_request'] is Map
        ? json['return_request'] as Map
        : (json['return'] is Map
            ? json['return'] as Map
            : (json['returns'] is List &&
                    (json['returns'] as List).isNotEmpty &&
                    json['returns'][0] is Map
                ? json['returns'][0] as Map
                : null));

    final rawReturnStatus = sanitizeString(json['return_status']) ??
        (returnReq != null ? sanitizeString(returnReq['status']) : null) ??
        sanitizeString(flags['return_status']) ??
        (statusUpper.contains('RETURN') ? rawStatus : null);

    final rawReturnNo = sanitizeString(json['return_number']) ??
        sanitizeString(json['return_no']) ??
        (returnReq != null
            ? (sanitizeString(returnReq['return_number']) ??
                sanitizeString(returnReq['return_no']))
            : null);

    final isReturnOrder = statusUpper.contains('RETURN') ||
        statusUpper == 'COMPLETED' ||
        statusUpper == 'REFUNDED' ||
        statusUpper == 'REJECTED';

    final effectiveReturnStatus = (rawReturnStatus != null && rawReturnStatus.isNotEmpty)
        ? rawReturnStatus
        : (isReturnOrder ? rawStatus : null);
    final effectiveReturnNumber = rawReturnNo;

    final returnItemId = returnReq != null
        ? sanitizeString(returnReq['order_item_id'] ??
            returnReq['item_id'] ??
            returnReq['product_variant_id'])
        : null;

    final returnProdName = returnReq != null
        ? sanitizeString(returnReq['product_name'] ?? returnReq['name'])
        : null;

    final returnCoins = returnReq != null
        ? ((returnReq['refund_coins_amount'] as num?)?.toInt() ??
            (returnReq['refund_coins'] as num?)?.toInt() ??
            (returnReq['coins'] as num?)?.toInt())
        : null;

    final updatedItems = parsedItems.map((item) {
      if (item.returnStatus != null && item.returnStatus!.isNotEmpty) {
        return item;
      }
      if (returnItemId != null && returnItemId.isNotEmpty) {
        if (item.id == returnItemId ||
            item.productVariantId == returnItemId ||
            item.productId == returnItemId) {
          return item.copyWith(returnStatus: effectiveReturnStatus ?? 'REQUESTED');
        }
      } else if (returnProdName != null &&
          returnProdName.isNotEmpty &&
          item.productName.toLowerCase().contains(returnProdName.toLowerCase())) {
        return item.copyWith(returnStatus: effectiveReturnStatus ?? 'REQUESTED');
      }
      return item;
    }).toList();

    return StoreOrderModel(
      id: json['id']?.toString() ?? '',
      orderNumber:
          json['order_number']?.toString() ??
          json['order_no']?.toString() ??
          json['order_id']?.toString() ??
          '',
      status: rawStatus,
      paymentStatus: json['payment_status']?.toString() ?? 'PAID_WITH_COINS',
      deliveryType:
          json['delivery_type']?.toString() ??
          json['delivery_mode']?.toString() ??
          'DELIVERY',
      subtotalCoins: subtotal,
      deliveryChargeCoins: deliveryCharge,
      discountCoins: discount,
      totalCoinsPaid: totalPaid,
      earnedCoinsDebited: earnedDebited,
      bonusCoinsDebited: bonusDebited,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      shippingAddress: addressJson != null
          ? StoreAddressModel.fromJson(addressJson)
          : null,
      deliveryPartner: deliveryPartnerModel,
      items: updatedItems,
      canCancel: flags['can_cancel'] == true,
      canTrack:
          json['status']?.toString().toUpperCase() != 'CANCELLED' &&
          json['status']?.toString().toUpperCase() != 'FAILED',
      canReturn: (rawStatus.toUpperCase() == 'DELIVERED') &&
          json['delivery_type']?.toString().toUpperCase() != 'DIGITAL' &&
          (parsedItems.isNotEmpty
              ? parsedItems.any((it) => it.isReturnable)
              : (json['return_allowed'] != false &&
                  json['is_returnable'] != false &&
                  json['can_return'] != false &&
                  json['customised'] != true)) &&
          (effectiveReturnStatus == null),
      returnStatus: effectiveReturnStatus,
      returnNumber: effectiveReturnNumber,
      returnOrderItemId: returnItemId,
      returnProductName: returnProdName,
      returnRefundCoins: returnCoins,
      slipUrl: json['slip_url']?.toString(),
      canDownloadSlip: statusUpper == 'DELIVERED',
    );
  }

  StoreOrderEntity toEntity() {
    return StoreOrderEntity(
      id: id,
      orderNumber: orderNumber,
      status: status,
      paymentStatus: paymentStatus,
      deliveryType: deliveryType,
      subtotalCoins: subtotalCoins,
      deliveryChargeCoins: deliveryChargeCoins,
      discountCoins: discountCoins,
      totalCoinsPaid: totalCoinsPaid,
      earnedCoinsDebited: earnedCoinsDebited,
      bonusCoinsDebited: bonusCoinsDebited,
      createdAt: createdAt,
      shippingAddress: shippingAddress?.toEntity(),
      deliveryPartner: deliveryPartner?.toEntity(),
      items: items.map((i) => i.toEntity()).toList(),
      canCancel: canCancel,
      canTrack: canTrack,
      canReturn: canReturn,
      returnStatus: returnStatus,
      returnNumber: returnNumber,
      returnOrderItemId: returnOrderItemId,
      returnProductName: returnProductName,
      returnRefundCoins: returnRefundCoins,
      slipUrl: slipUrl,
      canDownloadSlip: canDownloadSlip,
    );
  }
}
