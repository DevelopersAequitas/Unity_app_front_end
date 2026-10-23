import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../peers/domain/usecases/follow_user_usecase.dart';
import '../../../peers/domain/usecases/send_connection_request_usecase.dart';
import '../../../peers/domain/usecases/toggle_peer_bookmark_usecase.dart';
import '../../../peers/domain/usecases/unfollow_user_usecase.dart';
import '../../../p2p_meetings/presentation/widgets/scheduled/schedule_p2p_meeting_sheet.dart';
import '../../../peers/presentation/widgets/peer_card.dart';
import '../../../peers/presentation/widgets/peers_skeleton_loader.dart';
import '../../domain/usecases/get_followers_usecase.dart';
import '../bloc/followers_bloc.dart';
import '../bloc/followers_event.dart';
import '../bloc/followers_state.dart';
import '../widgets/followers_empty_view.dart';

class FollowersScreen extends StatefulWidget {
  final String? userId;
  final String? userName;
  final String? highlightPeerId;

  const FollowersScreen({
    super.key,
    this.userId,
    this.userName,
    this.highlightPeerId,
  });

  @override
  State<FollowersScreen> createState() => _FollowersScreenState();
}

class _FollowersScreenState extends State<FollowersScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _hasScrolledToHighlight = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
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
      context.read<FollowersBloc>().add(const FollowersLoadMoreRequested());
    }
  }

  void _onSearchClose(BuildContext context) {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    context.read<FollowersBloc>().add(const FollowersSearchChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FollowersBloc(
        getFollowersUseCase: context.read<GetFollowersUseCase>(),
        followUserUseCase: context.read<FollowUserUseCase>(),
        unfollowUserUseCase: context.read<UnfollowUserUseCase>(),
        togglePeerBookmarkUseCase: context.read<TogglePeerBookmarkUseCase>(),
        sendConnectionRequestUseCase:
            context.read<SendConnectionRequestUseCase>(),
      )..add(FollowersFetchRequested(userId: widget.userId)),
      child: Builder(
        builder: (blocContext) {
          return BlocListener<FollowersBloc, FollowersState>(
            listenWhen: (prev, curr) =>
                (curr.errorMessage != null &&
                    curr.status != FollowersStatus.failure &&
                    prev.errorMessage != curr.errorMessage) ||
                (widget.highlightPeerId != null &&
                    !_hasScrolledToHighlight &&
                    curr.status == FollowersStatus.success &&
                    curr.followers.isNotEmpty),
            listener: (context, state) {
              if (state.errorMessage != null) {
                AppSnackBar.showError(context, state.errorMessage!);
              }
              if (widget.highlightPeerId != null &&
                  !_hasScrolledToHighlight &&
                  state.status == FollowersStatus.success &&
                  state.followers.isNotEmpty) {
                final targetIndex = state.filteredFollowers.indexWhere(
                  (f) => f.id == widget.highlightPeerId,
                );
                if (targetIndex != -1) {
                  _hasScrolledToHighlight = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Future.delayed(const Duration(milliseconds: 250), () {
                      if (!_scrollController.hasClients || !mounted) return;
                      final targetOffset = (targetIndex * 148.0).clamp(
                        0.0,
                        _scrollController.position.maxScrollExtent,
                      );
                      _scrollController.animateTo(
                        targetOffset,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    });
                  });
                }
              }
            },
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppCommonBar(
                showBack: true,
                title: widget.userName != null
                    ? "${widget.userName}'s Followers"
                    : 'Followers',
                showSearch: true,
                isSearching: _isSearching,
                searchController: _searchController,
                searchHint: 'Search followers...',
                onSearchTap: () => setState(() => _isSearching = true),
                onSearchClose: () => _onSearchClose(blocContext),
                onSearchChanged: (query) {
                  blocContext
                      .read<FollowersBloc>()
                      .add(FollowersSearchChanged(query));
                },
                onBackTap: () => Navigator.of(context).pop(),
              ),
              body: AppGradientBackground(
                child: ResponsiveContainer(
                  child: BlocBuilder<FollowersBloc, FollowersState>(
                    builder: (context, state) {
                      if (state.status == FollowersStatus.loading &&
                          state.followers.isEmpty) {
                        return const PeersSkeletonLoader();
                      }

                      if (state.status == FollowersStatus.failure &&
                          state.followers.isEmpty) {
                        return AppErrorView(
                          message: state.errorMessage ??
                              'Failed to load followers',
                          onRetry: () {
                            context.read<FollowersBloc>().add(
                                  FollowersFetchRequested(
                                    userId: widget.userId,
                                    refresh: true,
                                  ),
                                );
                          },
                        );
                      }

                      final followers = state.filteredFollowers;

                      if (followers.isEmpty) {
                        return RefreshIndicator(
                          color: AppColor.primaryBlue,
                          onRefresh: () async {
                            context.read<FollowersBloc>().add(
                                  FollowersFetchRequested(
                                    userId: widget.userId,
                                    refresh: true,
                                  ),
                                );
                          },
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: FollowersEmptyView(
                                  isSearch: state.searchQuery.isNotEmpty,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: AppColor.primaryBlue,
                        onRefresh: () async {
                          context.read<FollowersBloc>().add(
                                FollowersFetchRequested(
                                  userId: widget.userId,
                                  refresh: true,
                                ),
                              );
                        },
                        child: ListView.separated(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(top: 8, bottom: 24),
                          itemCount:
                              followers.length + (state.isLoadingMore ? 1 : 0),
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            if (index == followers.length) {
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

                            final follower = followers[index];
                            final peer = follower.toPeerEntity();
                            final isHighlighted = widget.highlightPeerId != null &&
                                (follower.id == widget.highlightPeerId ||
                                    peer.id == widget.highlightPeerId);

                            return RepaintBoundary(
                              child: PeerCard(
                                key: ValueKey(
                                  '${peer.id}_${peer.isFollowing}_${peer.isBookmarked}_${peer.connectionStatus}_$isHighlighted',
                                ),
                                peer: peer,
                                isHighlighted: isHighlighted,
                                onConnect: () {
                                  context.read<FollowersBloc>().add(
                                        FollowersSendConnectionRequested(
                                          peer.id,
                                        ),
                                      );
                                },
                                onFollow: () {
                                  context.read<FollowersBloc>().add(
                                        FollowersToggleFollowRequested(
                                          followerId: peer.id,
                                          isCurrentlyFollowing:
                                              peer.isFollowing,
                                        ),
                                      );
                                },
                                onBookmark: () {
                                  context.read<FollowersBloc>().add(
                                        FollowersToggleBookmarkRequested(
                                          peerId: peer.id,
                                          isCurrentlyBookmarked:
                                              peer.isBookmarked,
                                        ),
                                      );
                                },
                                onScheduleP2P: peer.isConnected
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
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
