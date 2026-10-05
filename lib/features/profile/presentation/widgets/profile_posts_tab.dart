import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_highlight_wrapper.dart';
import '../../../home/domain/entities/timeline_author_entity.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_event.dart';
import '../../../home/presentation/widgets/post_comments_bottom_sheet.dart';
import '../../../home/presentation/widgets/timeline_card.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_posts_bloc.dart';
import '../bloc/profile_posts_event.dart';
import '../bloc/profile_posts_state.dart';
import '../bloc/profile_saved_posts_bloc.dart';
import '../bloc/profile_saved_posts_event.dart';

class ProfilePostsTab extends StatefulWidget {
  final ScrollController? scrollController;
  final String? highlightPostId;
  final bool openComments;

  const ProfilePostsTab({
    super.key,
    this.scrollController,
    this.highlightPostId,
    this.openComments = false,
  });

  @override
  State<ProfilePostsTab> createState() => _ProfilePostsTabState();
}

class _ProfilePostsTabState extends State<ProfilePostsTab> {
  final Map<String, GlobalKey> _postKeys = {};
  bool _hasScrolledToTarget = false;

  void _checkAndScrollToHighlightPost(List<dynamic> posts) {
    if (_hasScrolledToTarget ||
        widget.highlightPostId == null ||
        widget.highlightPostId!.isEmpty) {
      return;
    }

    final targetIndex = posts.indexWhere(
      (p) => p.id.toString() == widget.highlightPostId,
    );
    if (targetIndex == -1) return;

    final key = _postKeys[widget.highlightPostId];
    if (key == null || key.currentContext == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkAndScrollToHighlightPost(posts);
      });
      return;
    }

    _hasScrolledToTarget = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;

      final currentCtx = key.currentContext;
      if (currentCtx != null && currentCtx.mounted) {
        Scrollable.ensureVisible(
          currentCtx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
          alignment: 0.15,
        );

        if (widget.openComments) {
          await Future.delayed(const Duration(milliseconds: 350));
          if (!mounted) return;
          final targetPost = posts.firstWhere(
            (p) => p.id.toString() == widget.highlightPostId,
          );
          PostCommentsBottomSheet.show(
            context,
            postId: targetPost.id,
            totalComments: targetPost.commentsCount,
            onCommentAdded: () {
              context.read<ProfilePostsBloc>().add(
                ProfilePostCommentCountIncremented(targetPost.id),
              );
              try {
                context.read<ProfileSavedPostsBloc>().add(
                  ProfileSavedPostCommentCountIncremented(targetPost.id),
                );
              } catch (_) {}
            },
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfilePostsBloc, ProfilePostsState>(
      builder: (context, state) {
        if (state.status == ProfilePostsStatus.loading && state.posts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        if (state.status == ProfilePostsStatus.failure && state.posts.isEmpty) {
          return AppErrorView(
            title: 'Unable to Load Posts',
            message: state.errorMessage,
            onRetry: () => context.read<ProfilePostsBloc>().add(
              const ProfilePostsFetchRequested(),
            ),
            screenName: 'Profile Posts',
            isCompact: true,
          );
        }

        if (state.posts.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Column(
              children: [
                const Icon(
                  Icons.post_add_outlined,
                  size: 36,
                  color: AppColor.lightTextTertiary,
                ),
                const SizedBox(height: 8),
                Text(
                  'No posts yet',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: AppColor.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Share your business updates and insights with the community.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.lightTextTertiary,
                    fontSize: 11.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (widget.highlightPostId != null) {
          _checkAndScrollToHighlightPost(state.posts);
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.posts.length + (state.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == state.posts.length) {
              return Center(
                child: TextButton(
                  onPressed: () => context.read<ProfilePostsBloc>().add(
                    const ProfilePostsLoadMoreRequested(),
                  ),
                  child: const Text('Load More'),
                ),
              );
            }
            final rawPost = state.posts[index];
            final myProfile = context.read<ProfileBloc>().state.profile;
            final authorName = rawPost.author?.displayName.trim() ?? '';
            final isPlaceholder =
                rawPost.author == null ||
                authorName.isEmpty ||
                authorName.toLowerCase() == 'peer member' ||
                authorName.toLowerCase() == 'peers member';
            final post = (myProfile != null &&
                    (isPlaceholder ||
                        rawPost.author == null ||
                        rawPost.author!.id.isEmpty ||
                        rawPost.author!.id == myProfile.id))
                ? rawPost.copyWith(
                    author: TimelineAuthorEntity(
                      id: myProfile.id,
                      displayName: myProfile.displayName.isNotEmpty
                          ? myProfile.displayName
                          : (authorName.isNotEmpty &&
                                  authorName.toLowerCase() != 'peers member' &&
                                  authorName.toLowerCase() != 'peer member'
                              ? authorName
                              : 'Peers Member'),
                      firstName: myProfile.firstName,
                      lastName: myProfile.lastName,
                      profilePhotoUrl:
                          myProfile.profilePhotoUrl ??
                          rawPost.author?.profilePhotoUrl,
                      isVerified: myProfile.isVerified,
                      designation:
                          myProfile.designation ?? rawPost.author?.designation,
                      companyName:
                          myProfile.companyName ?? rawPost.author?.companyName,
                      level4Category: myProfile.mainBusinessCategory ??
                          rawPost.author?.level4Category,
                    ),
                  )
                : rawPost;

            final isTargetPost =
                widget.highlightPostId != null &&
                post.id.toString() == widget.highlightPostId;
            final itemKey = _postKeys.putIfAbsent(
              post.id.toString(),
              () => GlobalKey(),
            );

            Widget card = Container(
              key: itemKey,
              child: TimelineCard(
                item: post,
                autoPlay: false,
                onLikeTap: () {
                  final currentLiked = post.isLikedByMe;
                  final newLiked = !currentLiked;
                  final newCount = (post.likesCount + (newLiked ? 1 : -1))
                      .clamp(0, 9999999);
                  context.read<ProfilePostsBloc>().add(
                    ProfilePostLikeToggled(post.id),
                  );
                  try {
                    context.read<HomeBloc>().add(
                      HomePostLikeSyncRequested(
                        postId: post.id,
                        isLiked: newLiked,
                        likesCount: newCount,
                      ),
                    );
                  } catch (_) {}
                  try {
                    context.read<ProfileSavedPostsBloc>().add(
                      ProfileSavedPostLikeSyncRequested(
                        postId: post.id,
                        isLiked: newLiked,
                        likesCount: newCount,
                      ),
                    );
                  } catch (_) {}
                },
                onSaveTap: () {
                  final newSaved = !post.isSaved;
                  context.read<ProfilePostsBloc>().add(
                    ProfilePostSaveToggled(post.id),
                  );
                  try {
                    context.read<HomeBloc>().add(
                      HomePostSaveSyncRequested(
                        postId: post.id,
                        isSaved: newSaved,
                      ),
                    );
                  } catch (_) {}
                  try {
                    context.read<ProfileSavedPostsBloc>().add(
                      ProfileSavedPostSaveSyncRequested(
                        postId: post.id,
                        isSaved: newSaved,
                      ),
                    );
                  } catch (_) {}
                },
                onCommentTap: () {
                  PostCommentsBottomSheet.show(
                    context,
                    postId: post.id,
                    totalComments: post.commentsCount,
                    onCommentAdded: () {
                      context.read<ProfilePostsBloc>().add(
                        ProfilePostCommentCountIncremented(post.id),
                      );
                      try {
                        context.read<ProfileSavedPostsBloc>().add(
                          ProfileSavedPostCommentCountIncremented(post.id),
                        );
                      } catch (_) {}
                    },
                  );
                },
              ),
            );

            if (isTargetPost) {
              card = AppHighlightWrapper(
                isHighlighted: true,
                borderRadius: BorderRadius.circular(8),
                child: card,
              );
            }

            return card;
          },
        );
      },
    );
  }
}
