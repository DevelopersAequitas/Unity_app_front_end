import 'package:equatable/equatable.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartFetchRequested extends CartEvent {
  const CartFetchRequested();
}

class CartItemAddRequested extends CartEvent {
  final String productId;
  final String? variantId;
  final int quantity;

  const CartItemAddRequested({
    required this.productId,
    this.variantId,
    this.quantity = 1,
  });

  @override
  List<Object?> get props => [productId, variantId, quantity];
}

class CartItemQuantityUpdated extends CartEvent {
  final String cartItemId;
  final int quantity;

  const CartItemQuantityUpdated({
    required this.cartItemId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [cartItemId, quantity];
}

class CartItemRemoveRequested extends CartEvent {
  final String cartItemId;

  const CartItemRemoveRequested(this.cartItemId);

  @override
  List<Object?> get props => [cartItemId];
}

class CartClearRequested extends CartEvent {
  const CartClearRequested();
}
