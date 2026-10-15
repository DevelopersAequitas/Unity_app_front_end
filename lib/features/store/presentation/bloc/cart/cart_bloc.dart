import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/store_cart_entity.dart';
import '../../../domain/usecases/add_to_cart_usecase.dart';
import '../../../domain/usecases/get_cart_usecase.dart';
import '../../../domain/usecases/remove_cart_item_usecase.dart';
import '../../../domain/usecases/update_cart_item_usecase.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCartUseCase getCartUseCase;
  final AddToCartUseCase addToCartUseCase;
  final UpdateCartItemUseCase updateCartItemUseCase;
  final RemoveCartItemUseCase removeCartItemUseCase;

  CartBloc({
    required this.getCartUseCase,
    required this.addToCartUseCase,
    required this.updateCartItemUseCase,
    required this.removeCartItemUseCase,
  }) : super(const CartState()) {
    on<CartFetchRequested>(_onFetchRequested);
    on<CartItemAddRequested>(_onItemAddRequested);
    on<CartItemQuantityUpdated>(_onItemQuantityUpdated);
    on<CartItemRemoveRequested>(_onItemRemoveRequested);
    on<CartClearRequested>(_onClearRequested);
  }

  StoreCartEntity _preserveOrder(StoreCartEntity? prev, StoreCartEntity next) {
    if (prev == null || prev.items.isEmpty) return next;
    final orderMap = <String, int>{};
    for (int i = 0; i < prev.items.length; i++) {
      orderMap[prev.items[i].id] = i;
    }
    final sorted = List<StoreCartItemEntity>.from(next.items);
    sorted.sort((a, b) => (orderMap[a.id] ?? 9999).compareTo(orderMap[b.id] ?? 9999));
    return StoreCartEntity(items: sorted, totalQuantity: next.totalQuantity, subtotalCoins: next.subtotalCoins);
  }

  Future<void> _onFetchRequested(CartFetchRequested event, Emitter<CartState> emit) async {
    emit(state.copyWith(status: CartStatus.loading));
    try {
      final cart = await getCartUseCase();
      emit(state.copyWith(status: CartStatus.success, cart: _preserveOrder(state.cart, cart)));
    } catch (e) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onItemAddRequested(CartItemAddRequested event, Emitter<CartState> emit) async {
    final current = state.cart;
    emit(state.copyWith(isUpdatingItem: true));
    try {
      final cart = await addToCartUseCase(productId: event.productId, variantId: event.variantId, quantity: event.quantity);
      emit(state.copyWith(status: CartStatus.success, cart: _preserveOrder(current, cart), isUpdatingItem: false, successMessage: 'Item added to cart'));
    } catch (e) {
      emit(state.copyWith(isUpdatingItem: false, errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onItemQuantityUpdated(CartItemQuantityUpdated event, Emitter<CartState> emit) async {
    final current = state.cart;
    if (current != null) {
      final optimistic = current.items.map((i) {
        if (i.id == event.cartItemId) {
          return StoreCartItemEntity(
            id: i.id, productVariantId: i.productVariantId, productId: i.productId,
            title: i.title, variantName: i.variantName, imageUrl: i.imageUrl,
            unitCoinPrice: i.unitCoinPrice, quantity: event.quantity,
            totalCoins: i.unitCoinPrice * event.quantity, availableStock: i.availableStock,
          );
        }
        return i;
      }).toList();
      final q = optimistic.fold(0, (s, i) => s + i.quantity);
      final c = optimistic.fold(0, (s, i) => s + i.totalCoins);
      emit(state.copyWith(cart: StoreCartEntity(items: optimistic, totalQuantity: q, subtotalCoins: c), isUpdatingItem: true));
    } else {
      emit(state.copyWith(isUpdatingItem: true));
    }

    try {
      final cart = await updateCartItemUseCase(event.cartItemId, event.quantity);
      emit(state.copyWith(status: CartStatus.success, cart: _preserveOrder(current, cart), isUpdatingItem: false));
    } catch (e) {
      emit(state.copyWith(isUpdatingItem: false, errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onItemRemoveRequested(CartItemRemoveRequested event, Emitter<CartState> emit) async {
    final current = state.cart;
    emit(state.copyWith(isUpdatingItem: true));
    try {
      final cart = await removeCartItemUseCase(event.cartItemId);
      emit(state.copyWith(status: CartStatus.success, cart: _preserveOrder(current, cart), isUpdatingItem: false, successMessage: 'Item removed from cart'));
    } catch (e) {
      emit(state.copyWith(isUpdatingItem: false, errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onClearRequested(CartClearRequested event, Emitter<CartState> emit) async {
    emit(state.copyWith(
      cart: const StoreCartEntity(items: [], totalQuantity: 0, subtotalCoins: 0),
    ));
    try {
      final cart = await getCartUseCase();
      emit(state.copyWith(status: CartStatus.success, cart: cart));
    } catch (_) {}
  }
}
