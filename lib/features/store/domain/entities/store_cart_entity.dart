import 'package:equatable/equatable.dart';

class StoreCartItemEntity extends Equatable {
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

  const StoreCartItemEntity({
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

  bool get isMembership {
    final t = title.toLowerCase();
    final v = (variantName ?? '').toLowerCase();
    final pt = productType.toLowerCase();
    return pt == 'membership' ||
        pt == 'digital' ||
        t.contains('membership') ||
        v.contains('membership');
  }

  bool get isDigital => isMembership || productType.toUpperCase() == 'DIGITAL';

  @override
  List<Object?> get props => [
        id,
        productVariantId,
        productId,
        title,
        variantName,
        imageUrl,
        unitCoinPrice,
        quantity,
        totalCoins,
        availableStock,
        productType,
        minPurchaseQuantity,
        maxPurchaseQuantity,
      ];
}

class StoreCartEntity extends Equatable {
  final List<StoreCartItemEntity> items;
  final int totalQuantity;
  final int subtotalCoins;

  const StoreCartEntity({
    required this.items,
    required this.totalQuantity,
    required this.subtotalCoins,
  });

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  bool get hasMembership => items.any((i) => i.isMembership);
  bool get isMembershipOnly => items.isNotEmpty && items.every((i) => i.isMembership);
  StoreCartItemEntity? get membershipItem => items.where((i) => i.isMembership).firstOrNull;

  @override
  List<Object?> get props => [items, totalQuantity, subtotalCoins];
}
