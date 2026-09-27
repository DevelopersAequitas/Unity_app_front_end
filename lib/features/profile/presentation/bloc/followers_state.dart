import 'package:equatable/equatable.dart';
import '../../domain/entities/follower_entity.dart';

enum FollowersStatus { initial, loading, success, failure }

class FollowersState extends Equatable {
  final FollowersStatus status;
  final List<FollowerEntity> followers;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? userId;
  final Set<String> loadingFollowIds;
  final Set<String> loadingBookmarkIds;
  final Set<String> loadingConnectIds;
  final String? errorMessage;

  const FollowersState({
    this.status = FollowersStatus.initial,
    this.followers = const [],
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.userId,
    this.loadingFollowIds = const {},
    this.loadingBookmarkIds = const {},
    this.loadingConnectIds = const {},
    this.errorMessage,
  });

  List<FollowerEntity> get filteredFollowers {
    if (searchQuery.trim().isEmpty) return followers;
    final q = searchQuery.toLowerCase().trim();
    return followers.where((f) {
      final name = f.name.toLowerCase();
      final username = (f.username ?? '').toLowerCase();
      final desig = (f.designation ?? '').toLowerCase();
      final company = (f.companyName ?? '').toLowerCase();
      final city = (f.city ?? '').toLowerCase();
      final cat = (f.category ?? '').toLowerCase();
      return name.contains(q) ||
          username.contains(q) ||
          desig.contains(q) ||
          company.contains(q) ||
          city.contains(q) ||
          cat.contains(q);
    }).toList();
  }

  FollowersState copyWith({
    FollowersStatus? status,
    List<FollowerEntity>? followers,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? userId,
    Set<String>? loadingFollowIds,
    Set<String>? loadingBookmarkIds,
    Set<String>? loadingConnectIds,
    String? errorMessage,
  }) {
    return FollowersState(
      status: status ?? this.status,
      followers: followers ?? this.followers,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      userId: userId ?? this.userId,
      loadingFollowIds: loadingFollowIds ?? this.loadingFollowIds,
      loadingBookmarkIds: loadingBookmarkIds ?? this.loadingBookmarkIds,
      loadingConnectIds: loadingConnectIds ?? this.loadingConnectIds,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        followers,
        currentPage,
        hasMore,
        isLoadingMore,
        searchQuery,
        userId,
        loadingFollowIds,
        loadingBookmarkIds,
        loadingConnectIds,
        errorMessage,
      ];
}
