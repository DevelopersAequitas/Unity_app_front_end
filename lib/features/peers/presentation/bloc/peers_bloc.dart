import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../domain/entities/peer_entity.dart';
import '../../domain/usecases/follow_user_usecase.dart';
import '../../domain/usecases/get_all_peers_usecase.dart';
import '../../domain/usecases/get_bookmarked_peers_usecase.dart';
import '../../domain/usecases/send_connection_request_usecase.dart';
import '../../domain/usecases/toggle_peer_bookmark_usecase.dart';
import '../../domain/usecases/unfollow_user_usecase.dart';
import 'peers_event.dart';
import 'peers_state.dart';

class PeersBloc extends Bloc<PeersEvent, PeersState> {
  final GetAllPeersUseCase getAllPeersUseCase;
  final SendConnectionRequestUseCase sendConnectionRequestUseCase;
  final TogglePeerBookmarkUseCase togglePeerBookmarkUseCase;
  final GetBookmarkedPeersUseCase? getBookmarkedPeersUseCase;
  final FollowUserUseCase? followUserUseCase;
  final UnfollowUserUseCase? unfollowUserUseCase;
  StreamSubscription<PeerBusEvent>? _busSubscription;

  PeersBloc({
    required this.getAllPeersUseCase,
    required this.sendConnectionRequestUseCase,
    required this.togglePeerBookmarkUseCase,
    this.getBookmarkedPeersUseCase,
    this.followUserUseCase,
    this.unfollowUserUseCase,
  }) : super(const PeersState()) {
    on<PeersFetchRequested>(_onFetch);
    on<PeersRefreshRequested>(_onRefresh);
    on<BookmarkedPeersFetchRequested>(_onFetchBookmarkedPeers);
    on<BookmarkedPeersRefreshRequested>(_onRefreshBookmarkedPeers);
    on<BookmarkedPeersLoadMoreRequested>(_onLoadMoreBookmarkedPeers);
    on<PeersLoadMoreRequested>(_onLoadMore);
    on<PeersSearchChanged>(_onSearchChanged);
    on<PeersSortChanged>(_onSortChanged);
    on<PeerConnectRequested>(_onConnect);
    on<PeerBookmarkToggled>(_onBookmark);
    on<PeerFollowToggled>(_onFollowToggle);
    on<PeerStatusUpdated>(_onStatusUpdated);
    on<PeerFollowStatusSynced>((event, emit) {
      final updated = state.allPeers.map((p) {
        return p.id == event.peerId
            ? p.copyWith(isFollowing: event.isFollowing)
            : p;
      }).toList();
      final updatedBookmarks = state.bookmarkedPeersList.map((p) {
        return p.id == event.peerId
            ? p.copyWith(isFollowing: event.isFollowing)
            : p;
      }).toList();
      emit(state.copyWith(allPeers: updated, bookmarkedPeersList: updatedBookmarks));
    });
    on<PeerBookmarkStatusSynced>((event, emit) {
      final updated = state.allPeers.map((p) {
        return p.id == event.peerId
            ? p.copyWith(isBookmarked: event.isBookmarked)
            : p;
      }).toList();
      List<PeerEntity> updatedBookmarks;
      if (!event.isBookmarked) {
        updatedBookmarks = state.bookmarkedPeersList
            .where((p) => p.id != event.peerId)
            .toList();
      } else {
        final existingIndex =
            state.bookmarkedPeersList.indexWhere((p) => p.id == event.peerId);
        if (existingIndex >= 0) {
          updatedBookmarks = state.bookmarkedPeersList.map((p) {
            return p.id == event.peerId ? p.copyWith(isBookmarked: true) : p;
          }).toList();
        } else {
          final peerInAll =
              state.allPeers.where((p) => p.id == event.peerId).firstOrNull;
          if (peerInAll != null) {
            updatedBookmarks = [
              ...state.bookmarkedPeersList,
              peerInAll.copyWith(isBookmarked: true),
            ];
          } else {
            updatedBookmarks = state.bookmarkedPeersList;
          }
        }
      }
      final nextTotal = event.isBookmarked
          ? (state.totalBookmarks > 0 ? state.totalBookmarks + 1 : updatedBookmarks.length)
          : math.max(0, state.totalBookmarks > 0 ? state.totalBookmarks - 1 : updatedBookmarks.length);

      emit(state.copyWith(
        allPeers: updated,
        bookmarkedPeersList: updatedBookmarks,
        totalBookmarks: nextTotal,
      ));
    });
    on<PeerBlockedSynced>((event, emit) {
      final updatedAll = state.allPeers.where((p) => p.id != event.peerId).toList();
      final updatedBookmarks = state.bookmarkedPeersList.where((p) => p.id != event.peerId).toList();
      emit(state.copyWith(allPeers: updatedAll, bookmarkedPeersList: updatedBookmarks));
    });

    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (event is PeerConnectionAcceptedEvent) {
        add(PeerStatusUpdated(peerId: event.peerId, status: 'connected'));
      } else if (event is PeerConnectionRequestedEvent) {
        add(PeerStatusUpdated(peerId: event.peerId, status: 'pending'));
      } else if (event is PeerConnectionDeclinedEvent ||
          event is PeerConnectionCancelledEvent) {
        add(
          PeerStatusUpdated(
            peerId: event is PeerConnectionDeclinedEvent
                ? event.peerId
                : (event as PeerConnectionCancelledEvent).peerId,
            status: 'none',
          ),
        );
      } else if (event is PeerFollowToggledEvent) {
        add(
          PeerFollowStatusSynced(
            peerId: event.peerId,
            isFollowing: event.isFollowing,
          ),
        );
      } else if (event is PeerBookmarkToggledEvent) {
        add(
          PeerBookmarkStatusSynced(
            peerId: event.peerId,
            isBookmarked: event.isBookmarked,
          ),
        );
      } else if (event is PeerBlockedEvent) {
        add(PeerBlockedSynced(peerId: event.peerId));
      } else if (event is PeersSyncNeededEvent) {
        add(const PeersRefreshRequested());
      }
    });
  }

  List<PeerEntity> _applySort(List<PeerEntity> list, String sort) {
    final sorted = List<PeerEntity>.from(list);
    switch (sort) {
      case 'Alphabetical (A-Z)':
        sorted.sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );
        break;
      case 'Alphabetical (Z-A)':
        sorted.sort(
          (a, b) => b.displayName.toLowerCase().compareTo(
            a.displayName.toLowerCase(),
          ),
        );
        break;
      case 'Highest Impact':
        sorted.sort(
          (a, b) =>
              (b.lifeImpactedCount ?? 0).compareTo(a.lifeImpactedCount ?? 0),
        );
        break;
      case 'Most Recent':
      default:
        break;
    }
    return sorted;
  }

  /// Excludes system/org accounts that have no company, designation, or category.
  bool _isRealPeer(PeerEntity p) {
    final hasCompany =
        p.companyName != null && p.companyName!.trim().isNotEmpty;
    final hasDesignation =
        p.designation != null && p.designation!.trim().isNotEmpty;
    final hasCategory = p.category != null && p.category!.trim().isNotEmpty;
    return hasCompany || hasDesignation || hasCategory;
  }

  void _onStatusUpdated(PeerStatusUpdated event, Emitter<PeersState> emit) {
    final updated = state.allPeers.map((p) {
      return p.id == event.peerId
          ? p.copyWith(connectionStatus: event.status)
          : p;
    }).toList();
    final updatedBookmarks = state.bookmarkedPeersList.map((p) {
      return p.id == event.peerId
          ? p.copyWith(connectionStatus: event.status)
          : p;
    }).toList();
    emit(state.copyWith(
      allPeers: updated,
      bookmarkedPeersList: updatedBookmarks,
    ));
  }

  @override
  Future<void> close() {
    _busSubscription?.cancel();
    return super.close();
  }

  Future<void> _onFetch(
    PeersFetchRequested event,
    Emitter<PeersState> emit,
  ) async {
    // 1. Instant Cache-first load if empty
    if (state.allPeers.isEmpty) {
      final cached = await getAllPeersUseCase.getCached();
      if (cached.isNotEmpty) {
        final valid = cached.where((p) => _isRealPeer(p)).toList();
        final sorted = _applySort(valid, state.selectedSort);
        emit(
          state.copyWith(
            status: PeersStatus.success,
            allPeers: sorted,
            page: 1,
            hasMore: cached.length >= 20,
          ),
        );
      } else {
        emit(state.copyWith(status: PeersStatus.loading, page: 1));
      }
    }

    // 2. Background fresh remote fetch
    try {
      final peers = await getAllPeersUseCase(
        page: 1,
        search: state.searchQuery,
      );
      final validPeers = peers.where((p) => _isRealPeer(p)).toList();

      List<PeerEntity> resolvedPeers;
      if (validPeers.isNotEmpty) {
        if (state.searchQuery.isNotEmpty && state.allPeers.isNotEmpty) {
          final existingIds = state.allPeers.map((p) => p.id).toSet();
          resolvedPeers = [
            ...state.allPeers,
            ...validPeers.where((p) => !existingIds.contains(p.id)),
          ];
        } else {
          resolvedPeers = validPeers;
        }
      } else if (state.searchQuery.isNotEmpty) {
        // Backend search endpoint often only searches name, returning empty for city/company searches.
        // Fetch full peers list if local allPeers is empty so client-side filter can find matching peers.
        if (state.allPeers.isEmpty) {
          final allRemote = await getAllPeersUseCase(page: 1);
          resolvedPeers = allRemote.where((p) => _isRealPeer(p)).toList();
        } else {
          // Keep existing peers in memory so client-side filtering displays matches!
          resolvedPeers = state.allPeers;
        }
      } else {
        resolvedPeers = [];
      }

      final sortedPeers = _applySort(resolvedPeers, state.selectedSort);
      emit(
        state.copyWith(
          status: PeersStatus.success,
          allPeers: sortedPeers,
          hasMore: validPeers.length >= 20,
          page: 1,
          errorMessage: null,
        ),
      );
    } catch (e) {
      if (state.allPeers.isEmpty) {
        emit(
          state.copyWith(
            status: PeersStatus.failure,
            errorMessage: e.toString(),
          ),
        );
      }
    }
  }

  Future<void> _onRefresh(
    PeersRefreshRequested event,
    Emitter<PeersState> emit,
  ) async {
    try {
      final peers = await getAllPeersUseCase(
        page: 1,
        search: state.searchQuery,
      );
      var validPeers2 = peers.where((p) => _isRealPeer(p)).toList();
      if (validPeers2.isEmpty && state.searchQuery.isNotEmpty) {
        final allRemote = await getAllPeersUseCase(page: 1);
        validPeers2 = allRemote.where((p) => _isRealPeer(p)).toList();
      }
      final sortedPeers = _applySort(validPeers2, state.selectedSort);
      emit(
        state.copyWith(
          status: PeersStatus.success,
          allPeers: sortedPeers,
          hasMore: validPeers2.length >= 20,
          page: 1,
        ),
      );
    } catch (_) {}
  }

  Future<void> _onLoadMore(
    PeersLoadMoreRequested event,
    Emitter<PeersState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final newPeers = await getAllPeersUseCase(
        page: nextPage,
        search: state.searchQuery,
      );
      if (newPeers.isEmpty) {
        emit(state.copyWith(hasMore: false, isLoadingMore: false));
        return;
      }
      final validNewPeers = newPeers.where((p) => _isRealPeer(p)).toList();
      final existingIds = state.allPeers.map((p) => p.id).toSet();
      final uniqueNewPeers = validNewPeers
          .where((p) => !existingIds.contains(p.id))
          .toList();
      final combined = [...state.allPeers, ...uniqueNewPeers];
      emit(
        state.copyWith(
          allPeers: _applySort(combined, state.selectedSort),
          page: nextPage,
          hasMore: newPeers.length >= 20,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onSearchChanged(
    PeersSearchChanged event,
    Emitter<PeersState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query, page: 1));
    add(const PeersFetchRequested());
  }

  Future<void> _onSortChanged(
    PeersSortChanged event,
    Emitter<PeersState> emit,
  ) async {
    final sortedPeers = _applySort(state.allPeers, event.sort);
    emit(state.copyWith(selectedSort: event.sort, allPeers: sortedPeers));
  }

  Future<void> _onConnect(
    PeerConnectRequested event,
    Emitter<PeersState> emit,
  ) async {
    add(PeerStatusUpdated(peerId: event.peerId, status: 'pending'));
    PeersEventBus.instance.emit(
      PeerConnectionRequestedEvent(peerId: event.peerId),
    );
    try {
      await sendConnectionRequestUseCase(event.peerId);
    } catch (_) {}
  }

  Future<void> _onFollowToggle(
    PeerFollowToggled event,
    Emitter<PeersState> emit,
  ) async {
    final nextFollowing = !event.isCurrentlyFollowing;
    final updated = state.allPeers.map((p) {
      if (p.id == event.peerId) {
        return p.copyWith(isFollowing: nextFollowing);
      }
      return p;
    }).toList();
    final updatedBookmarks = state.bookmarkedPeersList.map((p) {
      if (p.id == event.peerId) {
        return p.copyWith(isFollowing: nextFollowing);
      }
      return p;
    }).toList();
    emit(state.copyWith(
      allPeers: updated,
      bookmarkedPeersList: updatedBookmarks,
    ));
    PeersEventBus.instance.emit(
      PeerFollowToggledEvent(peerId: event.peerId, isFollowing: nextFollowing),
    );

    try {
      if (event.isCurrentlyFollowing) {
        await unfollowUserUseCase?.call(event.peerId);
      } else {
        await followUserUseCase?.call(event.peerId);
      }
    } catch (_) {
      final reverted = state.allPeers.map((p) {
        if (p.id == event.peerId) {
          return p.copyWith(isFollowing: event.isCurrentlyFollowing);
        }
        return p;
      }).toList();
      final revertedBookmarks = state.bookmarkedPeersList.map((p) {
        if (p.id == event.peerId) {
          return p.copyWith(isFollowing: event.isCurrentlyFollowing);
        }
        return p;
      }).toList();
      emit(state.copyWith(
        allPeers: reverted,
        bookmarkedPeersList: revertedBookmarks,
      ));
      PeersEventBus.instance.emit(
        PeerFollowToggledEvent(
          peerId: event.peerId,
          isFollowing: event.isCurrentlyFollowing,
        ),
      );
    }
  }

  Future<void> _onFetchBookmarkedPeers(
    BookmarkedPeersFetchRequested event,
    Emitter<PeersState> emit,
  ) async {
    if (getBookmarkedPeersUseCase == null) return;

    // Instant cache-first load if empty
    if (state.bookmarkedPeersList.isEmpty) {
      final cached = await getBookmarkedPeersUseCase!.getCached();
      if (cached.isNotEmpty) {
        emit(state.copyWith(
          bookmarkedPeersList: cached,
          totalBookmarks: cached.length,
          isLoadingBookmarks: false,
          bookmarksPage: 1,
        ));
      } else {
        emit(state.copyWith(isLoadingBookmarks: true, bookmarksPage: 1));
      }
    }

    try {
      final result = await getBookmarkedPeersUseCase!(page: 1, limit: 15);
      final hasMore = result.currentPage < result.lastPage || result.peers.length >= 15;
      emit(state.copyWith(
        bookmarkedPeersList: result.peers,
        totalBookmarks: result.total,
        isLoadingBookmarks: false,
        bookmarksPage: 1,
        hasMoreBookmarks: hasMore,
        errorMessage: null,
      ));
      PeersEventBus.instance.emit(
        PeerBookmarkCountSyncedEvent(totalCount: result.total),
      );
    } catch (e) {
      if (state.bookmarkedPeersList.isEmpty) {
        emit(state.copyWith(
          isLoadingBookmarks: false,
          errorMessage: e.toString(),
        ));
      } else {
        emit(state.copyWith(isLoadingBookmarks: false));
      }
    }
  }

  Future<void> _onRefreshBookmarkedPeers(
    BookmarkedPeersRefreshRequested event,
    Emitter<PeersState> emit,
  ) async {
    if (getBookmarkedPeersUseCase == null) return;
    try {
      final result = await getBookmarkedPeersUseCase!(page: 1, limit: 15);
      final hasMore = result.currentPage < result.lastPage || result.peers.length >= 15;
      emit(state.copyWith(
        bookmarkedPeersList: result.peers,
        totalBookmarks: result.total,
        isLoadingBookmarks: false,
        bookmarksPage: 1,
        hasMoreBookmarks: hasMore,
      ));
      PeersEventBus.instance.emit(
        PeerBookmarkCountSyncedEvent(totalCount: result.total),
      );
    } catch (_) {}
  }

  Future<void> _onLoadMoreBookmarkedPeers(
    BookmarkedPeersLoadMoreRequested event,
    Emitter<PeersState> emit,
  ) async {
    if (getBookmarkedPeersUseCase == null) return;
    if (state.isLoadingBookmarks || state.isLoadingMoreBookmarks || !state.hasMoreBookmarks) {
      return;
    }
    emit(state.copyWith(isLoadingMoreBookmarks: true));
    try {
      final nextPage = state.bookmarksPage + 1;
      final result = await getBookmarkedPeersUseCase!(page: nextPage, limit: 15);
      if (result.peers.isEmpty) {
        emit(state.copyWith(hasMoreBookmarks: false, isLoadingMoreBookmarks: false));
        return;
      }
      final existingIds = state.bookmarkedPeersList.map((p) => p.id).toSet();
      final uniqueNewPeers = result.peers.where((p) => !existingIds.contains(p.id)).toList();
      final combined = [...state.bookmarkedPeersList, ...uniqueNewPeers];
      final hasMore = result.currentPage < result.lastPage && uniqueNewPeers.isNotEmpty;
      final total = result.total > combined.length ? result.total : combined.length;
      emit(
        state.copyWith(
          bookmarkedPeersList: combined,
          totalBookmarks: total,
          bookmarksPage: nextPage,
          hasMoreBookmarks: hasMore,
          isLoadingMoreBookmarks: false,
        ),
      );
      PeersEventBus.instance.emit(
        PeerBookmarkCountSyncedEvent(totalCount: total),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMoreBookmarks: false));
    }
  }

  Future<void> _onBookmark(
    PeerBookmarkToggled event,
    Emitter<PeersState> emit,
  ) async {
    final nextBookmark = !event.isCurrentlyBookmarked;
    final updated = state.allPeers.map((p) {
      if (p.id == event.peerId) {
        return p.copyWith(isBookmarked: nextBookmark);
      }
      return p;
    }).toList();

    List<PeerEntity> updatedBookmarks;
    if (!nextBookmark) {
      updatedBookmarks = state.bookmarkedPeersList
          .where((p) => p.id != event.peerId)
          .toList();
    } else {
      final exists = state.bookmarkedPeersList.any((p) => p.id == event.peerId);
      if (exists) {
        updatedBookmarks = state.bookmarkedPeersList
            .map((p) => p.id == event.peerId ? p.copyWith(isBookmarked: true) : p)
            .toList();
      } else {
        final peerInAll =
            state.allPeers.where((p) => p.id == event.peerId).firstOrNull;
        if (peerInAll != null) {
          updatedBookmarks = [
            ...state.bookmarkedPeersList,
            peerInAll.copyWith(isBookmarked: true),
          ];
        } else {
          updatedBookmarks = state.bookmarkedPeersList;
        }
      }
    }

    final nextTotal = nextBookmark
        ? (state.totalBookmarks > 0 ? state.totalBookmarks + 1 : updatedBookmarks.length)
        : math.max(0, state.totalBookmarks > 0 ? state.totalBookmarks - 1 : updatedBookmarks.length);

    emit(state.copyWith(
      allPeers: updated,
      bookmarkedPeersList: updatedBookmarks,
      totalBookmarks: nextTotal,
    ));

    PeersEventBus.instance.emit(
      PeerBookmarkToggledEvent(
        peerId: event.peerId,
        isBookmarked: nextBookmark,
      ),
    );
    PeersEventBus.instance.emit(
      PeerBookmarkCountSyncedEvent(totalCount: nextTotal),
    );

    try {
      await togglePeerBookmarkUseCase(
        event.peerId,
        event.isCurrentlyBookmarked,
      );
    } catch (_) {}
  }
}

