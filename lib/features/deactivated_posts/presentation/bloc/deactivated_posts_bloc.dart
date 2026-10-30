import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/deactivated_post_entity.dart';
import '../../domain/usecases/get_deactivated_posts_usecase.dart';
import 'deactivated_posts_event.dart';
import 'deactivated_posts_state.dart';

class DeactivatedPostsBloc
    extends Bloc<DeactivatedPostsEvent, DeactivatedPostsState> {
  final GetDeactivatedPostsUseCase getDeactivatedPostsUseCase;

  DeactivatedPostsBloc({required this.getDeactivatedPostsUseCase})
      : super(const DeactivatedPostsState()) {
    on<DeactivatedPostsFetchRequested>(_onFetchRequested);
    on<DeactivatedPostsRefreshRequested>(_onRefreshRequested);
    on<DeactivatedPostsLoadMoreRequested>(_onLoadMoreRequested);
  }

  /// Sorts posts in descending order from latest to oldest
  /// Uses deactivatedAt first, falling back to createdAt and updatedAt
  List<DeactivatedPostEntity> _sortLatestToOldest(List<DeactivatedPostEntity> list) {
    final sorted = List<DeactivatedPostEntity>.from(list);
    sorted.sort((a, b) {
      final dateA = a.deactivatedAt ??
          a.createdAt ??
          a.updatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final dateB = b.deactivatedAt ??
          b.createdAt ??
          b.updatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return dateB.compareTo(dateA); // Newest / latest timestamp first
    });
    return sorted;
  }

  Future<void> _onFetchRequested(
    DeactivatedPostsFetchRequested event,
    Emitter<DeactivatedPostsState> emit,
  ) async {
    emit(state.copyWith(status: DeactivatedPostsStatus.loading));
    try {
      final result = await getDeactivatedPostsUseCase(page: 1);
      final sortedItems = _sortLatestToOldest(result.items);
      emit(state.copyWith(
        status: DeactivatedPostsStatus.success,
        items: sortedItems,
        pagination: result.pagination,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DeactivatedPostsStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onRefreshRequested(
    DeactivatedPostsRefreshRequested event,
    Emitter<DeactivatedPostsState> emit,
  ) async {
    try {
      final result = await getDeactivatedPostsUseCase(page: 1);
      final sortedItems = _sortLatestToOldest(result.items);
      emit(state.copyWith(
        status: DeactivatedPostsStatus.success,
        items: sortedItems,
        pagination: result.pagination,
        errorMessage: null,
      ));
    } catch (_) {
      // Retain existing data on pull-to-refresh failure
    }
  }

  Future<void> _onLoadMoreRequested(
    DeactivatedPostsLoadMoreRequested event,
    Emitter<DeactivatedPostsState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.pagination.currentPage + 1;
      final result = await getDeactivatedPostsUseCase(page: nextPage);

      // Deduplicate by post id and re-sort latest to oldest
      final Map<String, DeactivatedPostEntity> itemMap = {
        for (final item in state.items) item.id: item,
      };
      for (final item in result.items) {
        itemMap[item.id] = item;
      }
      final sortedItems = _sortLatestToOldest(itemMap.values.toList());

      emit(state.copyWith(
        items: sortedItems,
        pagination: result.pagination,
        isLoadingMore: false,
      ));
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }
}
