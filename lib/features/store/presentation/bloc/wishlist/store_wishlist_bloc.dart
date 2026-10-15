import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/store_wishlist_repository.dart';
import 'store_wishlist_event.dart';
import 'store_wishlist_state.dart';

class StoreWishlistBloc extends Bloc<StoreWishlistEvent, StoreWishlistState> {
  final StoreWishlistRepository repository;

  StoreWishlistBloc({required this.repository}) : super(const StoreWishlistState()) {
    on<StoreWishlistFetchRequested>(_onFetchRequested);
    on<StoreWishlistToggleRequested>(_onToggleRequested);
    on<StoreWishlistRemoveRequested>(_onRemoveRequested);
    on<StoreWishlistMoveToCartRequested>(_onMoveToCartRequested);
    on<StoreWishlistClearRequested>(_onClearRequested);
  }

  Future<void> _onFetchRequested(
    StoreWishlistFetchRequested event,
    Emitter<StoreWishlistState> emit,
  ) async {
    emit(state.copyWith(status: StoreWishlistStatus.loading));
    try {
      final items = await repository.getWishlist();
      final ids = items.map((p) => p.id).toSet();
      emit(state.copyWith(
        status: StoreWishlistStatus.success,
        items: items,
        itemIds: ids,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreWishlistStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onToggleRequested(
    StoreWishlistToggleRequested event,
    Emitter<StoreWishlistState> emit,
  ) async {
    try {
      await repository.toggleWishlist(event.product);
      final items = await repository.getWishlist();
      final ids = items.map((p) => p.id).toSet();
      emit(state.copyWith(
        status: StoreWishlistStatus.success,
        items: items,
        itemIds: ids,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreWishlistStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRemoveRequested(
    StoreWishlistRemoveRequested event,
    Emitter<StoreWishlistState> emit,
  ) async {
    try {
      await repository.removeFromWishlist(event.productId);
      final items = await repository.getWishlist();
      final ids = items.map((p) => p.id).toSet();
      emit(state.copyWith(
        status: StoreWishlistStatus.success,
        items: items,
        itemIds: ids,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreWishlistStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onMoveToCartRequested(
    StoreWishlistMoveToCartRequested event,
    Emitter<StoreWishlistState> emit,
  ) async {
    try {
      await repository.moveToCart(event.productId);
      final items = await repository.getWishlist();
      final ids = items.map((p) => p.id).toSet();
      emit(state.copyWith(
        status: StoreWishlistStatus.success,
        items: items,
        itemIds: ids,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreWishlistStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onClearRequested(
    StoreWishlistClearRequested event,
    Emitter<StoreWishlistState> emit,
  ) async {
    try {
      await repository.clearWishlist();
      emit(state.copyWith(
        status: StoreWishlistStatus.success,
        items: const [],
        itemIds: const {},
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreWishlistStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
