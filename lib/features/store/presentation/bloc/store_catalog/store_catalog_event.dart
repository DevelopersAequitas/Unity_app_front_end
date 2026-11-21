import 'package:equatable/equatable.dart';

abstract class StoreCatalogEvent extends Equatable {
  const StoreCatalogEvent();

  @override
  List<Object?> get props => [];
}

class StoreCatalogFetchRequested extends StoreCatalogEvent {
  final String? categoryId;
  final String? categoryName;
  final String? type;
  final int? minCoins;
  final int? maxCoins;
  final String? sort;
  final String? query;

  const StoreCatalogFetchRequested({
    this.categoryId,
    this.categoryName,
    this.type,
    this.minCoins,
    this.maxCoins,
    this.sort,
    this.query,
  });

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    type,
    minCoins,
    maxCoins,
    sort,
    query,
  ];
}

class StoreCatalogSearchChanged extends StoreCatalogEvent {
  final String query;

  const StoreCatalogSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class StoreCatalogFilterChanged extends StoreCatalogEvent {
  final String? type;
  final int? minCoins;
  final int? maxCoins;
  final String? sort;
  final bool clearSort;
  final bool clearCoins;

  const StoreCatalogFilterChanged({
    this.type,
    this.minCoins,
    this.maxCoins,
    this.sort,
    this.clearSort = false,
    this.clearCoins = false,
  });

  @override
  List<Object?> get props => [
    type,
    minCoins,
    maxCoins,
    sort,
    clearSort,
    clearCoins,
  ];
}
