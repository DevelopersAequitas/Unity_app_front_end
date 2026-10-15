import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_cart_entity.dart';

enum CartStatus { initial, loading, success, failure }

class CartState extends Equatable {
  final CartStatus status;
  final StoreCartEntity? cart;
  final String? errorMessage;
  final String? successMessage;
  final bool isUpdatingItem;

  const CartState({
    this.status = CartStatus.initial,
    this.cart,
    this.errorMessage,
    this.successMessage,
    this.isUpdatingItem = false,
  });

  CartState copyWith({
    CartStatus? status,
    StoreCartEntity? cart,
    String? errorMessage,
    String? successMessage,
    bool? isUpdatingItem,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      errorMessage: errorMessage,
      successMessage: successMessage,
      isUpdatingItem: isUpdatingItem ?? this.isUpdatingItem,
    );
  }

  int get itemCount => cart?.totalQuantity ?? 0;

  @override
  List<Object?> get props => [
        status,
        cart,
        errorMessage,
        successMessage,
        isUpdatingItem,
      ];
}
