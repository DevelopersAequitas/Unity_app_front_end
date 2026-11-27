import 'package:equatable/equatable.dart';
import '../../../highlights/domain/entities/introduced_peer_entity.dart';
import '../../../home/domain/entities/timeline_item_entity.dart';
import '../../../milestones/domain/entities/milestone_entity.dart';
import '../../../profile/domain/entities/profile_entity.dart';

enum PeerProfileStatus { initial, loading, success, failure }

class PeerProfileState extends Equatable {
  final PeerProfileStatus status;
  final ProfileEntity? profile;
  final List<TimelineItemEntity> posts;
  final List<IntroducedPeerEntity> introducedPeers;
  final List<BadgeDetailEntity> earnedBadges;
  final bool isPostsLoading;
  final bool isIntroducedPeersLoading;
  final bool isBadgesLoading;
  final bool isActionLoading;
  final String? errorMessage;
  final int postsPage;
  final bool hasMorePosts;
  final bool isLoadingMorePosts;
  final bool isBlocked;
  final bool isBlockedByMe;
  final bool isBlockedByPeer;
  final bool isBlockLoading;
  final String peerNote;
  final bool isNoteLoading;
  final bool isSavingNote;

  const PeerProfileState({
    this.status = PeerProfileStatus.initial,
    this.profile,
    this.posts = const [],
    this.introducedPeers = const [],
    this.earnedBadges = const [],
    this.isPostsLoading = false,
    this.isIntroducedPeersLoading = false,
    this.isBadgesLoading = false,
    this.isActionLoading = false,
    this.errorMessage,
    this.postsPage = 1,
    this.hasMorePosts = false,
    this.isLoadingMorePosts = false,
    this.isBlocked = false,
    this.isBlockedByMe = false,
    this.isBlockedByPeer = false,
    this.isBlockLoading = false,
    this.peerNote = '',
    this.isNoteLoading = false,
    this.isSavingNote = false,
  });

  PeerProfileState copyWith({
    PeerProfileStatus? status,
    ProfileEntity? profile,
    List<TimelineItemEntity>? posts,
    List<IntroducedPeerEntity>? introducedPeers,
    List<BadgeDetailEntity>? earnedBadges,
    bool? isPostsLoading,
    bool? isIntroducedPeersLoading,
    bool? isBadgesLoading,
    bool? isActionLoading,
    String? errorMessage,
    int? postsPage,
    bool? hasMorePosts,
    bool? isLoadingMorePosts,
    bool? isBlocked,
    bool? isBlockedByMe,
    bool? isBlockedByPeer,
    bool? isBlockLoading,
    String? peerNote,
    bool? isNoteLoading,
    bool? isSavingNote,
  }) {
    return PeerProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      posts: posts ?? this.posts,
      introducedPeers: introducedPeers ?? this.introducedPeers,
      earnedBadges: earnedBadges ?? this.earnedBadges,
      isPostsLoading: isPostsLoading ?? this.isPostsLoading,
      isIntroducedPeersLoading:
          isIntroducedPeersLoading ?? this.isIntroducedPeersLoading,
      isBadgesLoading: isBadgesLoading ?? this.isBadgesLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      postsPage: postsPage ?? this.postsPage,
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      isLoadingMorePosts: isLoadingMorePosts ?? this.isLoadingMorePosts,
      isBlocked: isBlocked ?? this.isBlocked,
      isBlockedByMe: isBlockedByMe ?? this.isBlockedByMe,
      isBlockedByPeer: isBlockedByPeer ?? this.isBlockedByPeer,
      isBlockLoading: isBlockLoading ?? this.isBlockLoading,
      peerNote: peerNote ?? this.peerNote,
      isNoteLoading: isNoteLoading ?? this.isNoteLoading,
      isSavingNote: isSavingNote ?? this.isSavingNote,
    );
  }

  @override
  List<Object?> get props => [
        status,
        profile,
        posts,
        introducedPeers,
        earnedBadges,
        isPostsLoading,
        isIntroducedPeersLoading,
        isBadgesLoading,
        isActionLoading,
        errorMessage,
        postsPage,
        hasMorePosts,
        isLoadingMorePosts,
        isBlocked,
        isBlockedByMe,
        isBlockedByPeer,
        isBlockLoading,
        peerNote,
        isNoteLoading,
        isSavingNote,
      ];
}
