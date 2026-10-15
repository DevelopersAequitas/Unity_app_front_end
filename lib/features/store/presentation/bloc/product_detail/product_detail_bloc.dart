import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_product_detail_usecase.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetProductDetailUseCase getProductDetailUseCase;

  ProductDetailBloc({required this.getProductDetailUseCase})
      : super(const ProductDetailState()) {
    on<ProductDetailFetchRequested>(_onFetchRequested);
    on<ProductVariantSelected>(_onVariantSelected);
  }

  Future<void> _onFetchRequested(
    ProductDetailFetchRequested event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(state.copyWith(status: ProductDetailStatus.loading));
    try {
      final product = await getProductDetailUseCase(event.productId);
      final defaultVariant =
          product.variants.isNotEmpty ? product.variants.first : null;

      emit(state.copyWith(
        status: ProductDetailStatus.success,
        product: product,
        selectedVariant: defaultVariant,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProductDetailStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  void _onVariantSelected(
    ProductVariantSelected event,
    Emitter<ProductDetailState> emit,
  ) {
    emit(state.copyWith(selectedVariant: event.variant));
  }
}
