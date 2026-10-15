import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/store_product_entity.dart';
import '../../../domain/usecases/get_products_usecase.dart';
import '../../../domain/usecases/get_store_categories_usecase.dart';
import 'store_catalog_event.dart';
import 'store_catalog_state.dart';

class StoreCatalogBloc extends Bloc<StoreCatalogEvent, StoreCatalogState> {
  final GetProductsUseCase getProductsUseCase;
  final GetStoreCategoriesUseCase getStoreCategoriesUseCase;

  StoreCatalogBloc({
    required this.getProductsUseCase,
    required this.getStoreCategoriesUseCase,
  }) : super(const StoreCatalogState()) {
    on<StoreCatalogFetchRequested>(_onFetchRequested);
    on<StoreCatalogSearchChanged>(_onSearchChanged);
    on<StoreCatalogFilterChanged>(_onFilterChanged);
  }

  Future<void> _onFetchRequested(
    StoreCatalogFetchRequested event,
    Emitter<StoreCatalogState> emit,
  ) async {
    emit(state.copyWith(
      status: StoreCatalogStatus.loading,
      selectedCategoryId: event.categoryId,
      selectedCategoryName: event.categoryName,
      clearCategory: event.categoryId == null,
      selectedType: event.type,
      minCoins: event.minCoins,
      maxCoins: event.maxCoins,
      sort: event.sort,
      searchQuery: event.query ?? '',
    ));

    try {
      final categories = state.categories.isEmpty
          ? await getStoreCategoriesUseCase()
          : state.categories;

      final products = await getProductsUseCase(
        categoryId: event.categoryId,
        type: event.type,
        minCoins: event.minCoins,
        maxCoins: event.maxCoins,
        sort: event.sort,
        query: event.query ?? '',
      );

      emit(state.copyWith(
        status: StoreCatalogStatus.success,
        products: products,
        categories: categories,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreCatalogStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onSearchChanged(
    StoreCatalogSearchChanged event,
    Emitter<StoreCatalogState> emit,
  ) async {
    final isClearing = event.query.trim().isEmpty;
    emit(state.copyWith(
      status: StoreCatalogStatus.loading,
      searchQuery: event.query,
      clearCategory: isClearing,
    ));
    try {
      final categoryId = isClearing ? null : state.selectedCategoryId;
      final products = await getProductsUseCase(
        categoryId: categoryId,
        type: isClearing ? null : state.selectedType,
        minCoins: isClearing ? null : state.minCoins,
        maxCoins: isClearing ? null : state.maxCoins,
        sort: state.sort,
        query: event.query,
      );
      emit(state.copyWith(
        status: StoreCatalogStatus.success,
        products: products,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreCatalogStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onFilterChanged(
    StoreCatalogFilterChanged event,
    Emitter<StoreCatalogState> emit,
  ) async {
    final shouldClear = event.clearSort || event.sort == null;
    final targetSort = shouldClear ? null : event.sort;

    emit(state.copyWith(
      status: StoreCatalogStatus.loading,
      selectedType: event.type,
      minCoins: event.minCoins,
      maxCoins: event.maxCoins,
      sort: targetSort,
      clearSort: shouldClear,
    ));
    try {
      final products = await getProductsUseCase(
        categoryId: state.selectedCategoryId,
        type: event.type,
        minCoins: event.minCoins,
        maxCoins: event.maxCoins,
        sort: targetSort,
        query: state.searchQuery,
      );
      final sortedProducts = _applySort(products, targetSort);
      emit(state.copyWith(
        status: StoreCatalogStatus.success,
        products: sortedProducts,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StoreCatalogStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  List<StoreProductEntity> _applySort(List<StoreProductEntity> list, String? sort) {
    if (sort == null || sort.isEmpty) return list;
    final copy = List<StoreProductEntity>.from(list);
    if (sort == 'price_asc' || sort == 'coins_asc') {
      copy.sort((a, b) => a.coinPrice.compareTo(b.coinPrice));
    } else if (sort == 'price_desc' || sort == 'coins_desc') {
      copy.sort((a, b) => b.coinPrice.compareTo(a.coinPrice));
    } else if (sort == 'popular') {
      copy.sort((a, b) => (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0));
    }
    return copy;
  }
}
