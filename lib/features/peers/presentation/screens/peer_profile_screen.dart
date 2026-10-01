import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/features/peers/presentation/widgets/peer_profile/peer_introduced_peers_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/domain/usecases/record_profile_view_usecase.dart';
import '../bloc/peer_profile_bloc.dart';
import '../bloc/peer_profile_event.dart';
import '../bloc/peer_profile_state.dart';
import '../widgets/peer_profile/peer_profile_actions.dart';
import '../widgets/peer_profile/peer_profile_business_card.dart';
import '../widgets/peer_profile/peer_profile_chips_card.dart';
import '../widgets/peer_profile/peer_profile_contact_card.dart';
import '../widgets/peer_profile/peer_profile_header.dart';
import '../widgets/peer_profile/peer_profile_posts_section.dart';
import '../widgets/peer_profile/peer_profile_skeleton_loader.dart';
import '../widgets/peer_profile/peer_profile_social_links_card.dart';
import '../widgets/peer_profile/peer_profile_stats.dart';
import '../widgets/report_peer_bottom_sheet.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_event.dart';
import '../../../profile/presentation/bloc/profile_posts_bloc.dart';
import '../../../profile/presentation/bloc/profile_posts_event.dart';
import '../../../profile/presentation/widgets/profile_circles_card.dart';
import '../../../profile/presentation/widgets/profile_media_tab.dart';
import '../../../profile/presentation/widgets/profile_share_card_sheet.dart';
import '../../../testimonials/domain/usecases/get_given_testimonials_usecase.dart';
import '../../../testimonials/domain/usecases/get_received_testimonials_usecase.dart';
import '../../../testimonials/domain/usecases/get_user_testimonials_usecase.dart';
import '../../../testimonials/presentation/bloc/testimonials_bloc.dart';
import '../../../testimonials/presentation/bloc/testimonials_event.dart';
import '../../../testimonials/presentation/widgets/testimonials_card.dart';

class PeerProfileScreen extends StatelessWidget {
  final String peerId;
  final String? initialHighlightPostId;

  const PeerProfileScreen({
    super.key,
    required this.peerId,
    this.initialHighlightPostId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TestimonialsBloc(
        getReceivedTestimonialsUseCase: ctx
            .read<GetReceivedTestimonialsUseCase>(),
        getGivenTestimonialsUseCase: ctx.read<GetGivenTestimonialsUseCase>(),
        getUserTestimonialsUseCase: ctx.read<GetUserTestimonialsUseCase>(),
      )..add(TestimonialsFetchUserRequested(peerId)),
      child: _PeerProfileView(
        peerId: peerId,
        initialHighlightPostId: initialHighlightPostId,
      ),
    );
  }
}

class _PeerProfileView extends StatefulWidget {
  final String peerId;
  final String? initialHighlightPostId;

  const _PeerProfileView({required this.peerId, this.initialHighlightPostId});

  @override
  State<_PeerProfileView> createState() => _PeerProfileViewState();
}

class _PeerProfileViewState extends State<_PeerProfileView> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _postKeys = {};
  String? _highlightPostId;
  int _highlightPulseCount = 0;
  Timer? _highlightPulseTimer;
  bool _hasScrolledToTarget = false;

  @override
  void initState() {
    super.initState();
    final currentProfile = context.read<ProfileBloc>().state.profile;
    final currentUserId =
        currentProfile?.id ?? context.read<AuthBloc>().state.user?.id;
    final currentRefCode = currentProfile?.referralCode?.trim();
    final trimmed = widget.peerId.trim();

    final isMe = trimmed.isNotEmpty &&
        (trimmed == currentUserId ||
            (currentRefCode != null &&
                currentRefCode.isNotEmpty &&
                trimmed.toLowerCase() == currentRefCode.toLowerCase()));

    if (isMe) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.profile);
        }
      });
      return;
    }

    // Record profile view for other peer
    try {
      context.read<RecordProfileViewUseCase>()(trimmed);
    } catch (_) {}

    _highlightPostId = widget.initialHighlightPostId;
    context.read<PeerProfileBloc>().add(
      PeerProfileFetchRequested(widget.peerId),
    );
  }

  @override
  void dispose() {
    _highlightPulseTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _checkAndScrollToHighlightPost(List<dynamic> posts) {
    if (_hasScrolledToTarget ||
        _highlightPostId == null ||
        _highlightPostId!.isEmpty) {
      return;
    }

    final targetIndex = posts.indexWhere(
      (p) => p.id.toString() == _highlightPostId,
    );
    if (targetIndex == -1) return;

    final key = _postKeys[_highlightPostId];
    if (key == null || key.currentContext == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkAndScrollToHighlightPost(posts);
      });
      return;
    }

    _hasScrolledToTarget = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;

      final currentCtx = key.currentContext;
      if (currentCtx != null && currentCtx.mounted) {
        Scrollable.ensureVisible(
          currentCtx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
          alignment: 0.15,
        );

        // Start 3-time pulsing highlight animation
        _start3TimeHighlightPulse();
      }
    });
  }

  void _start3TimeHighlightPulse() {
    _highlightPulseTimer?.cancel();
    setState(() {
      _highlightPulseCount = 6; // 3 full ON/OFF cycles
    });

    _highlightPulseTimer = Timer.periodic(const Duration(milliseconds: 400), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _highlightPulseCount--;
        if (_highlightPulseCount <= 0) {
          timer.cancel();
          _highlightPostId = null;
        }
      });
    });
  }

  GlobalKey _getPostKey(String postId) {
    return _postKeys.putIfAbsent(postId, () => GlobalKey());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PeerProfileBloc, PeerProfileState>(
      listener: (context, state) {
        if (state.posts.isNotEmpty &&
            !_hasScrolledToTarget &&
            _highlightPostId != null) {
          _checkAndScrollToHighlightPost(state.posts);
        }
      },
      child: BlocBuilder<PeerProfileBloc, PeerProfileState>(
        buildWhen: (prev, curr) =>
            prev.profile?.displayName != curr.profile?.displayName,
        builder: (context, state) {
          final title = state.profile?.displayName.toUpperCase() ?? 'PEER';
          return Scaffold(
            backgroundColor: AppColor.lightBackground,
            appBar: AppCommonBar(
              title: title,
              showBack: true,
              showSearch: false,
              showNotifications: false,
              showProfile: false,
              showChat: false,
              onBackTap: () => Navigator.pop(context),
              actions: [
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: () => _showOptionsSheet(context),
                ),
              ],
            ),
            body: BlocBuilder<PeerProfileBloc, PeerProfileState>(
              builder: (context, state) {
                if (state.posts.isNotEmpty &&
                    !_hasScrolledToTarget &&
                    _highlightPostId != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _checkAndScrollToHighlightPost(state.posts);
                  });
                }
                return _buildBody(context, state);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, PeerProfileState state) {
    if (state.status == PeerProfileStatus.loading ||
        state.status == PeerProfileStatus.initial) {
      return const PeerProfileSkeletonLoader();
    }
    final bloc = context.read<PeerProfileBloc>();

    if (state.isBlocked) {
      final name = state.profile?.displayName ?? 'Peer';
      final avatar = state.profile?.profilePhotoUrl;
      final isBlockedByPeer =
          state.isBlockedByPeer || (state.profile?.isBlockedByPeer ?? false);

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (avatar != null && avatar.isNotEmpty)
                CircleAvatar(
                  radius: 36,
                  backgroundImage: NetworkImage(avatar),
                  backgroundColor: AppColor.lightSurfaceSubtle,
                )
              else
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF2F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.block_flipped,
                    size: 36,
                    color: AppColor.error,
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColor.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isBlockedByPeer
                    ? 'This peer has blocked you.'
                    : 'You have blocked this peer.',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.error,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isBlockedByPeer
                    ? 'You cannot view their profile details or interact with them.'
                    : 'You cannot view their profile details, activity, or contact them.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColor.lightTextSecondary,
                ),
              ),
              if (!isBlockedByPeer) ...[
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: state.isBlockLoading
                      ? null
                      : () => _confirmUnblock(context, bloc),
                  icon: state.isBlockLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.lock_open_rounded, size: 18),
                  label: const Text(
                    'Unblock Peer',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (state.status == PeerProfileStatus.failure || state.profile == null) {
      return AppErrorView(
        title: 'Unable to Load Member Profile',
        message: state.errorMessage,
        onRetry: () => context.read<PeerProfileBloc>().add(
          PeerProfileFetchRequested(widget.peerId),
        ),
        screenName: 'Member Profile',
      );
    }

    final profile = state.profile!;
    final isBlocked = state.isBlocked || profile.isBlocked;

    return RefreshIndicator(
      color: AppColor.primaryBlue,
      onRefresh: () async {
        bloc.add(PeerProfileFetchRequested(widget.peerId));
        context.read<TestimonialsBloc>().add(
          TestimonialsFetchUserRequested(widget.peerId),
        );
      },
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            PeerProfileHeader(
              profile: profile,
              onBookmarkToggle: () =>
                  bloc.add(const PeerProfileBookmarkToggled()),
            ),
            const SizedBox(height: 12),
            PeerProfileActions(
              profile: isBlocked ? profile.copyWith(isBlocked: true) : profile,
              onConnect: () => bloc.add(const PeerProfileConnectRequested()),
              onCancelRequest: () =>
                  bloc.add(const PeerProfileCancelRequestRequested()),
              onFollowToggle: () => bloc.add(const PeerProfileFollowToggled()),
            ),
            const SizedBox(height: 10),
            PeerProfileStats(profile: profile),
            const SizedBox(height: 10),
            PeerProfileContactCard(profile: profile),
            const SizedBox(height: 10),
            PeerProfileSocialLinksCard(profile: profile),
            const SizedBox(height: 10),
            PeerProfileBusinessCard(profile: profile),
            if (profile.circleMemberships.isNotEmpty ||
                profile.activeCircle != null) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ProfileCirclesCard(profile: profile),
              ),
            ],
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PeerIntroducedPeersCard(
                peerId: profile.id,
                peerName: profile.displayName,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TestimonialsCard(
                peerId: profile.id,
                peerName: profile.displayName,
              ),
            ),
            if (profile.skills.isNotEmpty) ...[
              const SizedBox(height: 10),
              PeerProfileChipsCard(
                icon: Icons.bar_chart_rounded,
                iconColor: AppColor.primaryBlue,
                title: 'Skills',
                items: profile.skills,
              ),
            ],
            if (profile.interests.isNotEmpty) ...[
              const SizedBox(height: 10),
              PeerProfileChipsCard(
                icon: Icons.favorite_rounded,
                iconColor: const Color(0xFFE91E63),
                title: 'Interests',
                items: profile.interests,
              ),
            ],
            if (profile.media.isNotEmpty ||
                (profile.profileVideoUrl != null &&
                    profile.profileVideoUrl!.trim().isNotEmpty) ||
                (profile.profileVideoId != null &&
                    profile.profileVideoId!.trim().isNotEmpty)) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.lightSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.lightBorder),
                  ),
                  child: ProfileMediaTab(profile: profile),
                ),
              ),
            ],
            const SizedBox(height: 10),
            PeerProfilePostsSection(
              profile: profile,
              posts: state.posts,
              isLoading: state.isPostsLoading,
              hasMore: state.hasMorePosts,
              isLoadingMore: state.isLoadingMorePosts,
              highlightPostId: _highlightPulseCount > 0
                  ? _highlightPostId
                  : null,
              isHighlightPulseActive:
                  _highlightPulseCount > 0 && _highlightPulseCount.isOdd,
              getPostKey: _getPostKey,
              onLoadMore: () =>
                  bloc.add(const PeerProfilePostsLoadMoreRequested()),
              onLikeTap: (id) {
                final matches = state.posts.where((p) => p.id == id);
                if (matches.isNotEmpty) {
                  final post = matches.first;
                  final currentLiked = post.isLikedByMe;
                  final newLiked = !currentLiked;
                  final newCount = (post.likesCount + (newLiked ? 1 : -1))
                      .clamp(0, 9999999);
                  bloc.add(PeerProfilePostLikeToggled(id));
                  try {
                    context.read<HomeBloc>().add(
                      HomePostLikeSyncRequested(
                        postId: id,
                        isLiked: newLiked,
                        likesCount: newCount,
                      ),
                    );
                  } catch (_) {}
                  try {
                    context.read<ProfilePostsBloc>().add(
                      ProfilePostLikeSyncRequested(
                        postId: id,
                        isLiked: newLiked,
                        likesCount: newCount,
                      ),
                    );
                  } catch (_) {}
                } else {
                  bloc.add(PeerProfilePostLikeToggled(id));
                }
              },
              onSaveTap: (id) {
                final matches = state.posts.where((p) => p.id == id);
                if (matches.isNotEmpty) {
                  final post = matches.first;
                  final newSaved = !post.isSaved;
                  bloc.add(PeerProfilePostSaveToggled(id));
                  try {
                    context.read<HomeBloc>().add(
                      HomePostSaveSyncRequested(postId: id, isSaved: newSaved),
                    );
                  } catch (_) {}
                  try {
                    context.read<ProfilePostsBloc>().add(
                      ProfilePostSaveSyncRequested(
                        postId: id,
                        isSaved: newSaved,
                      ),
                    );
                  } catch (_) {}
                } else {
                  bloc.add(PeerProfilePostSaveToggled(id));
                }
              },
            ),
            const SizedBox(height: 18),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16),
            //   child: Image.asset(
            //     'assets/images/end_screen_image.png',
            //     width: double.infinity,
            //     fit: BoxFit.fitWidth,
            //   ),
            // ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showOptionsSheet(BuildContext context) {
    final bloc = context.read<PeerProfileBloc>();
    final profile = bloc.state.profile;
    final isBlocked = bloc.state.isBlocked || (profile?.isBlocked ?? false);
    final isBlockedByPeer =
        bloc.state.isBlockedByPeer || (profile?.isBlockedByPeer ?? false);
    final isConnected =
        profile != null &&
        (profile.isConnected ||
            profile.connectionStatus.toLowerCase() == 'connected');

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.share_outlined,
                color: AppColor.lightTextPrimary,
              ),
              title: const Text(
                'Share Profile',
                style: TextStyle(fontWeight: FontWeight.w400),
              ),
              onTap: () {
                Navigator.pop(ctx);
                if (profile != null) {
                  ProfileShareCardSheet.show(context, profile: profile);
                }
              },
            ),
            if (isConnected)
              ListTile(
                leading: const Icon(
                  Icons.person_remove_outlined,
                  color: AppColor.error,
                ),
                title: const Text(
                  'Remove Connection',
                  style: TextStyle(
                    color: AppColor.error,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmRemoveConnection(context, bloc);
                },
              ),
            if (isBlocked && !isBlockedByPeer)
              ListTile(
                leading: const Icon(
                  Icons.lock_open_rounded,
                  color: AppColor.primaryBlue,
                ),
                title: const Text(
                  'Unblock Peer',
                  style: TextStyle(
                    color: AppColor.primaryBlue,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmUnblock(context, bloc);
                },
              )
            else if (!isBlocked)
              ListTile(
                leading: const Icon(Icons.block_flipped, color: AppColor.error),
                title: const Text(
                  'Block Peer',
                  style: TextStyle(
                    color: AppColor.error,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmBlock(context, bloc);
                },
              ),
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: AppColor.error),
              title: const Text(
                'Report User',
                style: TextStyle(
                  color: AppColor.error,
                  fontWeight: FontWeight.w400,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                final peerName = bloc.state.profile?.displayName ?? 'this user';
                ReportPeerBottomSheet.show(context, peerName: peerName);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmBlock(BuildContext context, PeerProfileBloc bloc) {
    final name = bloc.state.profile?.displayName ?? 'this peer';
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Block Peer',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        content: Text(
          'Are you sure you want to block $name? They will no longer be able to message you or view your profile updates.',
          style: const TextStyle(
            fontSize: 14,
            color: AppColor.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColor.lightTextSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              bloc.add(
                const PeerProfileBlockRequested(reason: 'Spam messages'),
              );
            },
            child: const Text(
              'Block',
              style: TextStyle(
                color: AppColor.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmUnblock(BuildContext context, PeerProfileBloc bloc) {
    final name = bloc.state.profile?.displayName ?? 'this peer';
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Unblock Peer',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        content: Text(
          'Are you sure you want to unblock $name? They will be able to view your profile and interact with you.',
          style: const TextStyle(
            fontSize: 14,
            color: AppColor.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColor.lightTextSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              bloc.add(PeerProfileUnblockRequested(peerId: widget.peerId));
            },
            child: const Text(
              'Unblock',
              style: TextStyle(
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveConnection(BuildContext context, PeerProfileBloc bloc) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Remove Connection',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        content: Text(
          'Are you sure you want to remove ${bloc.state.profile?.displayName ?? "this user"} from your connections?',
          style: const TextStyle(
            fontSize: 14,
            color: AppColor.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColor.lightTextSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              bloc.add(const PeerProfileRemoveConnectionRequested());
            },
            child: const Text(
              'Remove',
              style: TextStyle(
                color: AppColor.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
