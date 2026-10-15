import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_product_entity.dart';

abstract class StoreWishlistEvent extends Equatable {
  const StoreWishlistEvent();

  @override
  List<Object?> get props => [];
}

class StoreWishlistFetchRequested extends StoreWishlistEvent {
  const StoreWishlistFetchRequested();
}

class StoreWishlistToggleRequested extends StoreWishlistEvent {
  final StoreProductEntity product;

  const StoreWishlistToggleRequested(this.product);

  @override
  List<Object?> get props => [product];
}

class StoreWishlistRemoveRequested extends StoreWishlistEvent {
  final String productId;

  const StoreWishlistRemoveRequested(this.productId);

  @override
  List<Object?> get props => [productId];
}

class StoreWishlistMoveToCartRequested extends StoreWishlistEvent {
  final String productId;

  const StoreWishlistMoveToCartRequested(this.productId);

  @override
  List<Object?> get props => [productId];
}

class StoreWishlistClearRequested extends StoreWishlistEvent {
  const StoreWishlistClearRequested();
}
