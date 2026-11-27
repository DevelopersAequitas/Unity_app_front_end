import 'package:equatable/equatable.dart';

abstract class PeerProfileEvent extends Equatable {
  const PeerProfileEvent();

  @override
  List<Object?> get props => [];
}

class PeerProfileFetchRequested extends PeerProfileEvent {
  final String peerId;

  const PeerProfileFetchRequested(this.peerId);

  @override
  List<Object?> get props => [peerId];
}

class PeerProfileFollowToggled extends PeerProfileEvent {
  const PeerProfileFollowToggled();
}

class PeerProfileConnectRequested extends PeerProfileEvent {
  const PeerProfileConnectRequested();
}

class PeerProfileCancelRequestRequested extends PeerProfileEvent {
  const PeerProfileCancelRequestRequested();
}

class PeerProfileRemoveConnectionRequested extends PeerProfileEvent {
  const PeerProfileRemoveConnectionRequested();
}

class PeerProfileBookmarkToggled extends PeerProfileEvent {
  const PeerProfileBookmarkToggled();
}

class PeerProfilePostsLoadMoreRequested extends PeerProfileEvent {
  const PeerProfilePostsLoadMoreRequested();
}

class PeerProfilePostLikeToggled extends PeerProfileEvent {
  final String postId;
  const PeerProfilePostLikeToggled(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PeerProfilePostSaveToggled extends PeerProfileEvent {
  final String postId;
  const PeerProfilePostSaveToggled(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PeerProfilePostCommentCountIncremented extends PeerProfileEvent {
  final String postId;
  const PeerProfilePostCommentCountIncremented(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PeerProfilePostLikeSyncRequested extends PeerProfileEvent {
  final String postId;
  final bool isLiked;
  final int likesCount;

  const PeerProfilePostLikeSyncRequested({
    required this.postId,
    required this.isLiked,
    required this.likesCount,
  });

  @override
  List<Object?> get props => [postId, isLiked, likesCount];
}

class PeerProfilePostSaveSyncRequested extends PeerProfileEvent {
  final String postId;
  final bool isSaved;

  const PeerProfilePostSaveSyncRequested({
    required this.postId,
    required this.isSaved,
  });

  @override
  List<Object?> get props => [postId, isSaved];
}

class PeerProfileEventBusUpdateReceived extends PeerProfileEvent {
  final String peerId;
  final bool? isFollowing;
  final bool? isBookmarked;
  final String? connectionStatus;
  final bool? isConnected;
  final bool? isRequested;
  final bool? isBlocked;
  final bool? isBlockedByMe;
  final bool? isBlockedByPeer;

  const PeerProfileEventBusUpdateReceived({
    required this.peerId,
    this.isFollowing,
    this.isBookmarked,
    this.connectionStatus,
    this.isConnected,
    this.isRequested,
    this.isBlocked,
    this.isBlockedByMe,
    this.isBlockedByPeer,
  });

  @override
  List<Object?> get props => [
        peerId,
        isFollowing,
        isBookmarked,
        connectionStatus,
        isConnected,
        isRequested,
        isBlocked,
        isBlockedByMe,
        isBlockedByPeer,
      ];
}

class PeerProfileBlockRequested extends PeerProfileEvent {
  final String? peerId;
  final String? reason;
  const PeerProfileBlockRequested({this.peerId, this.reason});

  @override
  List<Object?> get props => [peerId, reason];
}

class PeerProfileUnblockRequested extends PeerProfileEvent {
  final String? peerId;
  const PeerProfileUnblockRequested({this.peerId});

  @override
  List<Object?> get props => [peerId];
}

class PeerProfileNoteSaved extends PeerProfileEvent {
  final String note;
  const PeerProfileNoteSaved(this.note);

  @override
  List<Object?> get props => [note];
}


