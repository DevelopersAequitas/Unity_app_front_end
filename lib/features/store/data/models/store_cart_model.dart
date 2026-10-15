import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_cart_entity.dart';
import 'store_order_model.dart';

class StoreCartItemModel {
  final String id;
  final String productVariantId;
  final String productId;
  final String title;
  final String? variantName;
  final String? imageUrl;
  final int unitCoinPrice;
  final int quantity;
  final int totalCoins;
  final int availableStock;
  final String productType;
  final int minPurchaseQuantity;
  final int? maxPurchaseQuantity;

  const StoreCartItemModel({
    required this.id,
    required this.productVariantId,
    required this.productId,
    required this.title,
    this.variantName,
    this.imageUrl,
    required this.unitCoinPrice,
    required this.quantity,
    required this.totalCoins,
    required this.availableStock,
    this.productType = 'PHYSICAL',
    this.minPurchaseQuantity = 1,
    this.maxPurchaseQuantity,
  });

  factory StoreCartItemModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? productMap;
    if (json['product'] is Map) {
      productMap = Map<String, dynamic>.from(json['product'] as Map);
    }
    Map<String, dynamic>? variantMap;
    if (json['variant'] is Map) {
      variantMap = Map<String, dynamic>.from(json['variant'] as Map);
    }

    final id = json['id']?.toString() ?? '';
    final prodId = json['product_id']?.toString() ?? productMap?['id']?.toString() ?? '';
    final varId = json['product_variant_id']?.toString() ??
        variantMap?['id']?.toString() ??
        json['variant_id']?.toString() ??
        '';

    final title = StoreOrderItemModel.formatProductDisplayName(
      json['product_name'] ??
          json['title'] ??
          json['name'] ??
          productMap?['name'] ??
          productMap?['title'],
    );

    final variantName = StoreOrderItemModel.formatVariantDisplay(
      json['variant_name'] ??
          variantMap?['name'] ??
          variantMap?['title'] ??
          variantMap?['attributes'] ??
          json['variant'] ??
          json['attributes'],
    );

    // Unit Coin Price
    int parseCoinPrice() {
      final candidates = [
        json['unit_coin_price'],
        json['coin_price'],
        json['unit_coins'],
        json['coins'],
        variantMap?['coin_price'],
        variantMap?['unit_coin_price'],
        productMap?['coin_price'],
        json['price'],
      ];
      for (final c in candidates) {
        if (c is num && c > 0) return c.toInt();
        if (c != null && int.tryParse(c.toString()) != null && int.parse(c.toString()) > 0) {
          return int.parse(c.toString());
        }
      }
      return 0;
    }

    final qty = (json['quantity'] as num?)?.toInt() ?? 1;
    final unitPrice = parseCoinPrice();

    // Total Coins
    int parseTotalCoins(int unitP, int q) {
      final candidates = [
        json['total_item_coins'],
        json['total_coins'],
        json['total_coin_price'],
        json['subtotal_coins'],
        json['total_price'],
      ];
      for (final c in candidates) {
        if (c is num && c > 0) return c.toInt();
        if (c != null && int.tryParse(c.toString()) != null && int.parse(c.toString()) > 0) {
          return int.parse(c.toString());
        }
      }
      return unitP * q;
    }

    final totalC = parseTotalCoins(unitPrice, qty);

    // Image URL resolution
    String extractImg() {
      final keys = ['image_url', 'image', 'thumbnail', 'thumbnail_url', 'cover_image', 'banner'];
      for (final k in keys) {
        final val = json[k];
        if (val is String && val.trim().isNotEmpty) return val.trim();
        if (val is Map) {
          final u = val['image_url'] ?? val['url'] ?? val['path'];
          if (u != null && u.toString().trim().isNotEmpty) return u.toString().trim();
        }
      }
      final primary = json['primary_image'];
      if (primary is Map) {
        final u = primary['image_url'] ?? primary['url'] ?? primary['path'];
        if (u != null && u.toString().trim().isNotEmpty) return u.toString().trim();
      } else if (primary is String && primary.trim().isNotEmpty) {
        return primary.trim();
      }
      if (productMap != null) {
        for (final k in keys) {
          final val = productMap[k];
          if (val is String && val.trim().isNotEmpty) return val.trim();
          if (val is Map) {
            final u = val['image_url'] ?? val['url'] ?? val['path'];
            if (u != null && u.toString().trim().isNotEmpty) return u.toString().trim();
          }
        }
        final pPrimary = productMap['primary_image'];
        if (pPrimary is Map) {
          final u = pPrimary['image_url'] ?? pPrimary['url'] ?? pPrimary['path'];
          if (u != null && u.toString().trim().isNotEmpty) return u.toString().trim();
        } else if (pPrimary is String && pPrimary.trim().isNotEmpty) {
          return pPrimary.trim();
        }
      }
      return '';
    }

    final resolvedImg = MediaUrlUtils.resolve(extractImg());
    final rawStock = json['available_stock'] ?? variantMap?['stock_qty'] ?? productMap?['stock_qty'];
    final stock = (rawStock is num) ? rawStock.toInt() : (int.tryParse(rawStock?.toString() ?? '') ?? 999);

    final rawType = json['product_type']?.toString() ??
        productMap?['product_type']?.toString() ??
        json['type']?.toString() ??
        productMap?['type']?.toString() ??
        json['category_name']?.toString() ??
        productMap?['category_name']?.toString() ??
        '';
    final isMem = title.toLowerCase().contains('membership') ||
        (variantName?.toLowerCase().contains('membership') ?? false) ||
        rawType.toLowerCase().contains('membership');
    final parsedType = isMem ? 'MEMBERSHIP' : (rawType.isNotEmpty ? rawType : 'PHYSICAL');

    final minQty = (json['min_quantity_per_order'] as num?)?.toInt() ??
        (productMap?['min_quantity_per_order'] as num?)?.toInt() ??
        (json['min_purchase_quantity'] as num?)?.toInt() ??
        (productMap?['min_purchase_quantity'] as num?)?.toInt() ??
        (json['min_quantity'] as num?)?.toInt() ??
        (productMap?['min_quantity'] as num?)?.toInt() ??
        (json['min_order_quantity'] as num?)?.toInt() ??
        1;
    final maxQty = (json['max_quantity_per_order'] as num?)?.toInt() ??
        (productMap?['max_quantity_per_order'] as num?)?.toInt() ??
        (json['max_purchase_quantity'] as num?)?.toInt() ??
        (productMap?['max_purchase_quantity'] as num?)?.toInt() ??
        (json['max_quantity'] as num?)?.toInt() ??
        (productMap?['max_quantity'] as num?)?.toInt() ??
        (json['max_order_quantity'] as num?)?.toInt();

    return StoreCartItemModel(
      id: id,
      productVariantId: varId,
      productId: prodId,
      title: title,
      variantName: variantName,
      imageUrl: resolvedImg.isNotEmpty ? resolvedImg : null,
      unitCoinPrice: unitPrice,
      quantity: qty,
      totalCoins: totalC,
      availableStock: stock,
      productType: parsedType,
      minPurchaseQuantity: minQty,
      maxPurchaseQuantity: maxQty,
    );
  }

  StoreCartItemEntity toEntity() {
    return StoreCartItemEntity(
      id: id,
      productVariantId: productVariantId,
      productId: productId,
      title: title,
      variantName: variantName,
      imageUrl: imageUrl,
      unitCoinPrice: unitCoinPrice,
      quantity: quantity,
      totalCoins: totalCoins,
      availableStock: availableStock,
      productType: productType,
      minPurchaseQuantity: minPurchaseQuantity,
      maxPurchaseQuantity: maxPurchaseQuantity,
    );
  }
}

class StoreCartModel {
  final List<StoreCartItemModel> items;
  final int totalQuantity;
  final int subtotalCoins;

  const StoreCartModel({
    required this.items,
    required this.totalQuantity,
    required this.subtotalCoins,
  });

  factory StoreCartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? json['cart_items'] as List? ?? [];
    final parsedItems = rawItems
        .whereType<Map>()
        .map((m) => StoreCartItemModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    final int? rawSubtotal = (json['subtotal_coins'] as num?)?.toInt() ??
        (json['total_coins'] as num?)?.toInt() ??
        (json['subtotal'] as num?)?.toInt();
    final int subtotal = rawSubtotal ??
        parsedItems.fold<int>(0, (acc, item) => acc + item.totalCoins);

    final int? rawQty = (json['total_quantity'] as num?)?.toInt() ??
        (json['items_count'] as num?)?.toInt();
    final int totalQty = rawQty ??
        parsedItems.fold<int>(0, (acc, item) => acc + item.quantity);
    return StoreCartModel(
      items: parsedItems,
      totalQuantity: totalQty,
      subtotalCoins: subtotal,
    );
  }

  StoreCartEntity toEntity() {
    return StoreCartEntity(
      items: items.map((i) => i.toEntity()).toList(),
      totalQuantity: totalQuantity,
      subtotalCoins: subtotalCoins,
    );
  }
}
