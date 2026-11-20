import 'package:equatable/equatable.dart';
import '../../../domain/entities/store_category_entity.dart';
import '../../../domain/entities/store_product_entity.dart';

enum StoreCatalogStatus { initial, loading, success, failure }

class StoreCatalogState extends Equatable {
  final StoreCatalogStatus status;
  final List<StoreProductEntity> products;
  final List<StoreCategoryEntity> categories;
  final String? selectedCategoryId;
  final String? selectedCategoryName;
  final String? selectedType;
  final int? minCoins;
  final int? maxCoins;
  final String? sort;
  final String searchQuery;
  final String? errorMessage;

  const StoreCatalogState({
    this.status = StoreCatalogStatus.initial,
    this.products = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.selectedCategoryName,
    this.selectedType,
    this.minCoins,
    this.maxCoins,
    this.sort,
    this.searchQuery = '',
    this.errorMessage,
  });

  StoreCatalogState copyWith({
    StoreCatalogStatus? status,
    List<StoreProductEntity>? products,
    List<StoreCategoryEntity>? categories,
    String? selectedCategoryId,
    String? selectedCategoryName,
    String? selectedType,
    int? minCoins,
    int? maxCoins,
    String? sort,
    String? searchQuery,
    String? errorMessage,
    bool clearCategory = false,
    bool clearSort = false,
    bool clearCoins = false,
  }) {
    return StoreCatalogState(
      status: status ?? this.status,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      selectedCategoryName: clearCategory
          ? null
          : (selectedCategoryName ?? this.selectedCategoryName),
      selectedType: selectedType ?? this.selectedType,
      minCoins: clearCoins ? null : (minCoins ?? this.minCoins),
      maxCoins: clearCoins ? null : (maxCoins ?? this.maxCoins),
      sort: clearSort ? null : (sort ?? this.sort),
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    categories,
    selectedCategoryId,
    selectedCategoryName,
    selectedType,
    minCoins,
    maxCoins,
    sort,
    searchQuery,
    errorMessage,
  ];
}
