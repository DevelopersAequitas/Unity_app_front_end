import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../bloc/peers_bloc.dart';
import '../bloc/peers_event.dart';
import '../bloc/peers_state.dart';
import '../widgets/peer_card.dart';
import '../../../p2p_meetings/presentation/widgets/scheduled/schedule_p2p_meeting_sheet.dart';
import '../widgets/peers_invite_header_card.dart';
import '../widgets/peers_skeleton_loader.dart';
import 'connections_screen.dart';
import 'matches_screen.dart';
import 'near_me_screen.dart';
import 'package:geolocator/geolocator.dart';
import '../bloc/near_me_bloc.dart';
import '../bloc/near_me_event.dart';
import 'peer_requests_screen.dart';
import '../widgets/peers_bottom_nav_bar.dart';

class MyPeersScreen extends StatefulWidget {
  final int initialTabIndex;
  final String? initialSearchQuery;
  const MyPeersScreen({super.key, this.initialTabIndex = 0, this.initialSearchQuery});

  @override
  State<MyPeersScreen> createState() => _MyPeersScreenState();
}

class _MyPeersScreenState extends State<MyPeersScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  late int _activeTab;
  late final Set<int> _visitedTabs;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 4);
    _visitedTabs = {_activeTab};
    _scrollController.addListener(_onScroll);
    final bloc = context.read<PeersBloc>();
    if (widget.initialSearchQuery != null &&
        widget.initialSearchQuery!.trim().isNotEmpty) {
      _isSearching = true;
      _searchController.text = widget.initialSearchQuery!;
      bloc.add(PeersSearchChanged(widget.initialSearchQuery!));
    } else if (bloc.state.searchQuery.isNotEmpty) {
      bloc.add(const PeersSearchChanged(''));
    } else if (bloc.state.status == PeersStatus.initial ||
        bloc.state.status == PeersStatus.failure ||
        bloc.state.peers.isEmpty) {
      bloc.add(const PeersFetchRequested());
    } else {
      bloc.add(const PeersRefreshRequested());
    }
    if (_activeTab == 4) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNearMeSelection();
      });
    }
  }

  void _onTabSelected(int index) {
    setState(() {
      _activeTab = index;
      _visitedTabs.add(index);
    });
    if (index == 4) {
      _handleNearMeSelection();
    }
  }

  Future<void> _handleNearMeSelection() async {
    final bloc = context.read<NearMeBloc>();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          AppSnackBar.showInfo(
            context,
            'Please enable GPS location services to find nearby peers.',
          );
        }
        bloc.add(const NearMeFetchRequested(refresh: true));
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever && mounted) {
        AppSnackBar.showError(
          context,
          'Location permission is permanently denied. Please enable it in app settings.',
        );
      }
    } catch (_) {
      // Fallback
    }
    if (mounted) {
      bloc.add(const NearMeFetchRequested(refresh: true));
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= (maxScroll - 300)) {
      final peersBloc = context.read<PeersBloc>();
      if (!peersBloc.state.isLoadingMore && peersBloc.state.hasMore) {
        peersBloc.add(const PeersLoadMoreRequested());
      }
    }
  }

  void _onSearchClose() {
    _searchDebounce?.cancel();
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    context.read<PeersBloc>().add(const PeersSearchChanged(''));
  }

  String get _currentTitle {
    switch (_activeTab) {
      case 1:
        return 'Connections';
      case 2:
        return 'Requests';
      case 3:
        return 'Matches';
      case 4:
        return 'Nearby Peers';
      default:
        return 'All Peers';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        appBar: AppCommonBar(
          title: _currentTitle,
          showBack: Navigator.canPop(context),
          showSearch: _activeTab == 0,
          showChat: true,
          showNotifications: true,
          showProfile: true,
          isSearching: _isSearching,
          searchController: _searchController,
          searchHint: 'Search peers by name, company, city...',
          onSearchTap: () => setState(() => _isSearching = true),
          onSearchClose: _onSearchClose,
          onSearchChanged: (query) {
            _searchDebounce?.cancel();
            if (query.trim().isEmpty) {
              context.read<PeersBloc>().add(const PeersSearchChanged(''));
              return;
            }
            _searchDebounce = Timer(const Duration(milliseconds: 250), () {
              if (!mounted) return;
              context.read<PeersBloc>().add(PeersSearchChanged(query));
            });
          },
          onNotificationsTap: () {
            Navigator.of(context).pushNamed(AppRoutes.notifications);
          },
          onProfileTap: () {
            Navigator.of(context).pushNamed(AppRoutes.profile);
          },
          onBackTap: () => Navigator.of(context).pop(),
        ),
        bottomNavigationBar: PeersBottomNavBar(
          selectedIndex: _activeTab,
          onItemSelected: _onTabSelected,
        ),
        body: ResponsiveContainer(
          child: Column(
            children: [
              const PeersInviteHeaderCard(),
              Expanded(
                child: IndexedStack(
                  index: _activeTab,
                  children: [
                    _buildAllPeersTab(),
                    _visitedTabs.contains(1)
                        ? const ConnectionsScreen(isTab: true)
                        : const SizedBox.shrink(),
                    _visitedTabs.contains(2)
                        ? const PeerRequestsScreen(isTab: true)
                        : const SizedBox.shrink(),
                    _visitedTabs.contains(3)
                        ? const MatchesScreen(isTab: true)
                        : const SizedBox.shrink(),
                    _visitedTabs.contains(4)
                        ? const NearMeScreen(isTab: true)
                        : const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkAndFillViewport(PeersState state) {
    if (_activeTab != 0 ||
        state.status != PeersStatus.success ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _activeTab != 0 || !_scrollController.hasClients) return;
      final peersBloc = context.read<PeersBloc>();
      if (peersBloc.state.status != PeersStatus.success ||
          !peersBloc.state.hasMore ||
          peersBloc.state.isLoadingMore) {
        return;
      }
      if (_scrollController.position.extentAfter < 300) {
        peersBloc.add(const PeersLoadMoreRequested());
      }
    });
  }

  Widget _buildAllPeersTab() {
    return BlocBuilder<PeersBloc, PeersState>(
      builder: (context, state) {
        _checkAndFillViewport(state);
        return RefreshIndicator(
          color: AppColor.primaryBlue,
          onRefresh: () async {
            context.read<PeersBloc>().add(const PeersRefreshRequested());
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 0, bottom: 4),
                  // child: PeersSectionHeader(
                  //   selectedSort: state.selectedSort,
                  //   onSortTap: () {
                  //     PeersSortBottomSheet.show(
                  //       context,
                  //       selectedSort: state.selectedSort,
                  //       onSortSelected: (sort) {
                  //         context.read<PeersBloc>().add(PeersSortChanged(sort));
                  //       },
                  //     );
                  //   },
                  // ),
                ),
              ),
              if ((state.status == PeersStatus.loading || state.isLoadingMore) &&
                  state.peers.isEmpty)
                const SliverToBoxAdapter(child: PeersSkeletonLoader())
              else if (state.status == PeersStatus.failure &&
                  state.peers.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    title: 'Unable to Load Peers',
                    message: state.errorMessage,
                    onRetry: () => context.read<PeersBloc>().add(
                      const PeersRefreshRequested(),
                    ),
                    screenName: 'Peers Directory',
                  ),
                )
              else if (state.peers.isEmpty)
                SliverToBoxAdapter(child: _buildEmptyState(state.searchQuery))
              else
                SliverList.builder(
                  itemCount: state.peers.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == state.peers.length) {
                      if (state.isLoadingMore) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColor.primaryBlue,
                            ),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Center(
                          child: TextButton(
                            onPressed: () => context
                                .read<PeersBloc>()
                                .add(const PeersLoadMoreRequested()),
                            child: const Text(
                              'Load more peers',
                              style: TextStyle(
                                color: AppColor.primaryBlue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final peer = state.peers[index];
                    final statusLower = peer.connectionStatus.toLowerCase();
                    final isConnected =
                        statusLower == 'connected' ||
                        statusLower == 'approved' ||
                        statusLower == 'accepted';

                    return RepaintBoundary(
                      child: PeerCard(
                        key: ValueKey(
                          '${peer.id}_${peer.isFollowing}_${peer.isBookmarked}_${peer.connectionStatus}',
                        ),
                        peer: peer,
                        onConnect: () {
                          context.read<PeersBloc>().add(
                            PeerConnectRequested(peer.id),
                          );
                        },
                        onFollow: () {
                          context.read<PeersBloc>().add(
                            PeerFollowToggled(
                              peerId: peer.id,
                              isCurrentlyFollowing: peer.isFollowing,
                            ),
                          );
                        },
                        onScheduleP2P: isConnected
                            ? () {
                                ScheduleP2pMeetingSheet.show(
                                  context,
                                  initialPeer: peer,
                                  onSuccess: () {
                                    AppSnackBar.showSuccess(
                                      context,
                                      'Meeting invitation sent successfully',
                                    );
                                  },
                                );
                              }
                            : null,
                        onMessage: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.directChat,
                            arguments: {
                              'peer_id': peer.id,
                              'peer_name': peer.displayName,
                              'peer_avatar': peer.profilePhotoUrl,
                            },
                          );
                        },
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.peerProfile,
                            arguments: peer.id,
                          );
                        },
                        onBookmark: () {
                          context.read<PeersBloc>().add(
                            PeerBookmarkToggled(
                              peerId: peer.id,
                              isCurrentlyBookmarked: peer.isBookmarked,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 80 + MediaQuery.of(context).padding.bottom,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String query) {
    final isSearching = query.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            isSearching
                ? Icons.search_off_rounded
                : Icons.people_outline_rounded,
            size: 48,
            color: AppColor.lightTextDisabled,
          ),
          const SizedBox(height: 12),
          Text(
            isSearching ? 'No peers found for "$query"' : 'No peers found',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColor.lightTextPrimary,
            ),
          ),
          if (isSearching) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                context.read<PeersBloc>().add(const PeersSearchChanged(''));
              },
              child: const Text('Clear search'),
            ),
          ],
        ],
      ),
    );
  }
}
