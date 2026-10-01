import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/circle_category_entity.dart';
import '../../domain/usecases/get_category_subcategories_usecase.dart';
import 'circle_subcategories_event.dart';
import 'circle_subcategories_state.dart';

class CircleSubcategoriesBloc
    extends Bloc<CircleSubcategoriesEvent, CircleSubcategoriesState> {
  final GetCategorySubcategoriesUseCase getCategorySubcategoriesUseCase;

  CircleSubcategoriesBloc({
    required this.getCategorySubcategoriesUseCase,
    CircleCategoryEntity? initialSelectedCategory,
    bool initialIsOther = false,
  }) : super(
         CircleSubcategoriesState(
           selectedSubcategory: initialSelectedCategory,
           isOtherSelected: initialIsOther,
         ),
       ) {
    on<CircleSubcategoriesFetchRequested>(_onFetchRequested);
    on<CircleSubcategoriesLoadMoreRequested>(_onLoadMoreRequested);
    on<CircleSubcategoriesSearchChanged>(_onSearchChanged);
    on<CircleSubcategorySelected>(_onSubcategorySelected);
  }

  Future<void> _onFetchRequested(
    CircleSubcategoriesFetchRequested event,
    Emitter<CircleSubcategoriesState> emit,
  ) async {
    if (event.isRefresh) {
      emit(state.copyWith(isRefreshing: true, circleId: event.circleId));
    } else {
      emit(
        state.copyWith(
          status: CircleSubcategoriesStatus.loading,
          circleId: event.circleId,
        ),
      );
    }

    try {
      final result = await getCategorySubcategoriesUseCase(
        event.circleId,
        page: 1,
        perPage: 30,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      final selected = state.selectedSubcategory;
      CircleCategoryEntity? matchedSelected = selected;
      if (selected != null && !state.isOtherSelected) {
        final found = result.categories.where((c) {
          if (c.id.isNotEmpty && selected.id.isNotEmpty) {
            return c.id.toString() == selected.id.toString();
          }
          return c.name.trim().toLowerCase() ==
              selected.name.trim().toLowerCase();
        }).firstOrNull;
        if (found != null) {
          matchedSelected = found;
        }
      }

      emit(
        state.copyWith(
          status: CircleSubcategoriesStatus.success,
          circleId: event.circleId,
          allSubcategories: result.categories,
          filteredSubcategories: result.categories,
          selectedSubcategory: matchedSelected,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          perPage: result.perPage,
          totalCount: result.total,
          hasMore: result.hasMore,
          isRefreshing: false,
          isLoadingMore: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CircleSubcategoriesStatus.error,
          errorMessage: 'Failed to load specializations. Please try again.',
          isRefreshing: false,
          isLoadingMore: false,
        ),
      );
    }
  }

  Future<void> _onLoadMoreRequested(
    CircleSubcategoriesLoadMoreRequested event,
    Emitter<CircleSubcategoriesState> emit,
  ) async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        state.circleId.isEmpty ||
        state.status != CircleSubcategoriesStatus.success) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = state.currentPage + 1;
      final result = await getCategorySubcategoriesUseCase(
        state.circleId,
        page: nextPage,
        perPage: 30,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      final currentList = List<CircleCategoryEntity>.from(
        state.filteredSubcategories,
      );
      final existingIds = currentList.map((e) => e.id).toSet();
      final existingNames = currentList
          .map((e) => e.name.toLowerCase().trim())
          .toSet();

      for (final cat in result.categories) {
        final trimmedName = cat.name.toLowerCase().trim();
        if ((cat.id.isNotEmpty && !existingIds.contains(cat.id)) ||
            (cat.id.isEmpty && !existingNames.contains(trimmedName))) {
          currentList.add(cat);
          if (cat.id.isNotEmpty) existingIds.add(cat.id);
          existingNames.add(trimmedName);
        }
      }

      emit(
        state.copyWith(
          allSubcategories: currentList,
          filteredSubcategories: currentList,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          perPage: result.perPage,
          totalCount: result.total > 0 ? result.total : state.totalCount,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onSearchChanged(
    CircleSubcategoriesSearchChanged event,
    Emitter<CircleSubcategoriesState> emit,
  ) async {
    final query = event.query.trim();
    emit(state.copyWith(searchQuery: query));

    // Refetch page 1 with search query
    add(CircleSubcategoriesFetchRequested(state.circleId));
  }

  void _onSubcategorySelected(
    CircleSubcategorySelected event,
    Emitter<CircleSubcategoriesState> emit,
  ) {
    emit(
      state.copyWith(
        selectedSubcategory: event.subcategory,
        isOtherSelected: event.isOther,
        clearSelected: event.isOther,
      ),
    );
  }
}
