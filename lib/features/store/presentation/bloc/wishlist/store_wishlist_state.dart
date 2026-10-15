import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_product_entity.dart';

enum StoreWishlistStatus { initial, loading, success, failure }

class StoreWishlistState extends Equatable {
  final StoreWishlistStatus status;
  final List<StoreProductEntity> items;
  final Set<String> itemIds;
  final String? errorMessage;

  const StoreWishlistState({
    this.status = StoreWishlistStatus.initial,
    this.items = const [],
    this.itemIds = const {},
    this.errorMessage,
  });

  int get itemCount => items.length;

  bool isWishlisted(String productId) => itemIds.contains(productId);

  StoreWishlistState copyWith({
    StoreWishlistStatus? status,
    List<StoreProductEntity>? items,
    Set<String>? itemIds,
    String? errorMessage,
  }) {
    return StoreWishlistState(
      status: status ?? this.status,
      items: items ?? this.items,
      itemIds: itemIds ?? this.itemIds,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, itemIds, errorMessage];
}
