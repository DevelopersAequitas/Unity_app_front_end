import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_product_entity.dart';

abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

class ProductDetailFetchRequested extends ProductDetailEvent {
  final String productId;

  const ProductDetailFetchRequested(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ProductVariantSelected extends ProductDetailEvent {
  final ProductVariantEntity variant;

  const ProductVariantSelected(this.variant);

  @override
  List<Object?> get props => [variant];
}
