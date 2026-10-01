import 'package:equatable/equatable.dart';
import '../../domain/entities/circle_category_entity.dart';

enum CircleSubcategoriesStatus { initial, loading, success, error }

class CircleSubcategoriesState extends Equatable {
  final CircleSubcategoriesStatus status;
  final String circleId;
  final List<CircleCategoryEntity> allSubcategories;
  final List<CircleCategoryEntity> filteredSubcategories;
  final CircleCategoryEntity? selectedSubcategory;
  final bool isOtherSelected;
  final String searchQuery;
  final String? errorMessage;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;

  const CircleSubcategoriesState({
    this.status = CircleSubcategoriesStatus.initial,
    this.circleId = '',
    this.allSubcategories = const [],
    this.filteredSubcategories = const [],
    this.selectedSubcategory,
    this.isOtherSelected = false,
    this.searchQuery = '',
    this.errorMessage,
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 30,
    this.totalCount = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
  });

  bool isCatSelected(CircleCategoryEntity cat) {
    if (isOtherSelected || selectedSubcategory == null) return false;
    if (selectedSubcategory!.id.isNotEmpty && cat.id.isNotEmpty) {
      if (selectedSubcategory!.id.toString() == cat.id.toString()) return true;
    }
    return selectedSubcategory!.name.trim().toLowerCase() ==
        cat.name.trim().toLowerCase();
  }

  CircleSubcategoriesState copyWith({
    CircleSubcategoriesStatus? status,
    String? circleId,
    List<CircleCategoryEntity>? allSubcategories,
    List<CircleCategoryEntity>? filteredSubcategories,
    CircleCategoryEntity? selectedSubcategory,
    bool? isOtherSelected,
    String? searchQuery,
    String? errorMessage,
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    bool clearSelected = false,
  }) {
    return CircleSubcategoriesState(
      status: status ?? this.status,
      circleId: circleId ?? this.circleId,
      allSubcategories: allSubcategories ?? this.allSubcategories,
      filteredSubcategories:
          filteredSubcategories ?? this.filteredSubcategories,
      selectedSubcategory: clearSelected
          ? null
          : (selectedSubcategory ?? this.selectedSubcategory),
      isOtherSelected: isOtherSelected ?? this.isOtherSelected,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
        status,
        circleId,
        allSubcategories,
        filteredSubcategories,
        selectedSubcategory,
        isOtherSelected,
        searchQuery,
        errorMessage,
        currentPage,
        lastPage,
        perPage,
        totalCount,
        hasMore,
        isLoadingMore,
        isRefreshing,
      ];
}
