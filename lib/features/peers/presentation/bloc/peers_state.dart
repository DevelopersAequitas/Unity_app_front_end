import 'package:equatable/equatable.dart';
import '../../domain/entities/peer_entity.dart';

enum PeersStatus { initial, loading, success, failure }

class PeersState extends Equatable {
  final PeersStatus status;
  final List<PeerEntity> allPeers;
  final List<PeerEntity> bookmarkedPeersList;
  final bool isLoadingBookmarks;
  final bool isLoadingMoreBookmarks;
  final bool hasMoreBookmarks;
  final int bookmarksPage;
  final int totalBookmarks;
  final bool hasMore;
  final bool isLoadingMore;
  final int page;
  final String searchQuery;
  final String selectedSort;
  final String? errorMessage;

  const PeersState({
    this.status = PeersStatus.initial,
    this.allPeers = const [],
    this.bookmarkedPeersList = const [],
    this.isLoadingBookmarks = false,
    this.isLoadingMoreBookmarks = false,
    this.hasMoreBookmarks = true,
    this.bookmarksPage = 1,
    this.totalBookmarks = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.page = 1,
    this.searchQuery = '',
    this.selectedSort = 'Most Recent',
    this.errorMessage,
  });

  static bool isNotConnected(PeerEntity p) {
    final status = p.connectionStatus.toLowerCase();
    return status != 'connected' &&
        status != 'approved' &&
        status != 'accepted' &&
        status != 'is_connected';
  }

  /// Returns filtered peers based on searchQuery.
  List<PeerEntity> get peers {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return allPeers.where(isNotConnected).toList();
    }
    return allPeers.where((p) => matchesQuery(p, q)).toList();
  }

  /// Returns bookmarked peers fetched from /bookmarked-peers or local bookmarks.
  List<PeerEntity> get bookmarkedPeers {
    final q = searchQuery.trim().toLowerCase();
    final sourceList = bookmarkedPeersList.isNotEmpty
        ? bookmarkedPeersList
        : allPeers.where((p) => p.isBookmarked).toList();

    if (q.isEmpty) return sourceList;
    return sourceList.where((p) => matchesQuery(p, q)).toList();
  }

  static bool matchesQuery(PeerEntity p, String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return true;

    final city = (p.city ?? '').toLowerCase();
    final fields = [
      p.displayName.toLowerCase(),
      (p.firstName ?? '').toLowerCase(),
      (p.lastName ?? '').toLowerCase(),
      (p.companyName ?? '').toLowerCase(),
      (p.designation ?? '').toLowerCase(),
      (p.category ?? '').toLowerCase(),
      city,
    ];

    if (fields.any((field) => field.contains(query))) return true;

    // Support reverse containment (e.g. q is "Ahmedabad, Gujarat" and city is "Ahmedabad")
    if (city.isNotEmpty && query.contains(city)) return true;

    // Support multi-word / comma-separated queries (e.g. "hyderabad, in" or "priyanka shah")
    final tokens = query
        .split(RegExp(r'[\s,]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.length > 1) {
      final combined = fields.where((f) => f.isNotEmpty).join(' ');
      if (tokens.every(combined.contains)) return true;
    }

    return false;
  }

  PeersState copyWith({
    PeersStatus? status,
    List<PeerEntity>? allPeers,
    List<PeerEntity>? bookmarkedPeersList,
    bool? isLoadingBookmarks,
    bool? isLoadingMoreBookmarks,
    bool? hasMoreBookmarks,
    int? bookmarksPage,
    int? totalBookmarks,
    bool? hasMore,
    bool? isLoadingMore,
    int? page,
    String? searchQuery,
    String? selectedSort,
    String? errorMessage,
  }) {
    return PeersState(
      status: status ?? this.status,
      allPeers: allPeers ?? this.allPeers,
      bookmarkedPeersList: bookmarkedPeersList ?? this.bookmarkedPeersList,
      isLoadingBookmarks: isLoadingBookmarks ?? this.isLoadingBookmarks,
      isLoadingMoreBookmarks: isLoadingMoreBookmarks ?? this.isLoadingMoreBookmarks,
      hasMoreBookmarks: hasMoreBookmarks ?? this.hasMoreBookmarks,
      bookmarksPage: bookmarksPage ?? this.bookmarksPage,
      totalBookmarks: totalBookmarks ?? this.totalBookmarks,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedSort: selectedSort ?? this.selectedSort,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allPeers,
        bookmarkedPeersList,
        isLoadingBookmarks,
        isLoadingMoreBookmarks,
        hasMoreBookmarks,
        bookmarksPage,
        totalBookmarks,
        hasMore,
        isLoadingMore,
        page,
        searchQuery,
        selectedSort,
        errorMessage,
      ];
}
