import 'package:equatable/equatable.dart';
import 'store_banner_entity.dart';
import 'store_category_entity.dart';
import 'store_config_entity.dart';
import 'store_product_entity.dart';
import 'store_wallet_entity.dart';

class StoreHomeDataEntity extends Equatable {
  final StoreConfigEntity config;
  final List<StoreBannerEntity> banners;
  final List<StoreCategoryEntity> categories;
  final List<StoreProductEntity> featuredProducts;
  final List<StoreProductEntity>? allProducts;
  final StoreWalletEntity? wallet;

  const StoreHomeDataEntity({
    required this.config,
    required this.banners,
    required this.categories,
    required this.featuredProducts,
    this.allProducts,
    this.wallet,
  });

  List<StoreProductEntity> get safeAllProducts => allProducts ?? const [];

  @override
  List<Object?> get props => [
    config,
    banners,
    categories,
    featuredProducts,
    allProducts,
    wallet,
  ];

  dynamic get membershipStatus => null;
}
