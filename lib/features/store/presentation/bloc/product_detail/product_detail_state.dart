import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_product_entity.dart';

enum ProductDetailStatus { initial, loading, success, failure }

class ProductDetailState extends Equatable {
  final ProductDetailStatus status;
  final StoreProductEntity? product;
  final ProductVariantEntity? selectedVariant;
  final String? errorMessage;

  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.selectedVariant,
    this.errorMessage,
  });

  int get effectivePrice {
    final variantPrice = selectedVariant?.coinPrice ?? 0;
    if (variantPrice > 0) return variantPrice;
    return product?.coinPrice ?? 0;
  }

  int get availableStock =>
      selectedVariant?.availableQty ?? product?.stockQty ?? 0;

  bool get isInStock => availableStock > 0;

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    StoreProductEntity? product,
    ProductVariantEntity? selectedVariant,
    String? errorMessage,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: product ?? this.product,
      selectedVariant: selectedVariant ?? this.selectedVariant,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        product,
        selectedVariant,
        errorMessage,
      ];
}
