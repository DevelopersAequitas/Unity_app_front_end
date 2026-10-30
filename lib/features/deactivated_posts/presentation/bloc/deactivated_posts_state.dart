import 'package:equatable/equatable.dart';
import '../../domain/entities/deactivated_post_entity.dart';

enum DeactivatedPostsStatus { initial, loading, success, failure }

class DeactivatedPostsState extends Equatable {
  final DeactivatedPostsStatus status;
  final List<DeactivatedPostEntity> items;
  final DeactivatedPostsPaginationEntity pagination;
  final bool isLoadingMore;
  final String? errorMessage;

  const DeactivatedPostsState({
    this.status = DeactivatedPostsStatus.initial,
    this.items = const [],
    this.pagination = const DeactivatedPostsPaginationEntity(),
    this.isLoadingMore = false,
    this.errorMessage,
  });

  bool get hasMore => pagination.hasMore;

  DeactivatedPostsState copyWith({
    DeactivatedPostsStatus? status,
    List<DeactivatedPostEntity>? items,
    DeactivatedPostsPaginationEntity? pagination,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return DeactivatedPostsState(
      status: status ?? this.status,
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        pagination,
        isLoadingMore,
        errorMessage,
      ];
}

