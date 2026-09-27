import 'package:equatable/equatable.dart';

abstract class FollowersEvent extends Equatable {
  const FollowersEvent();

  @override
  List<Object?> get props => [];
}

class FollowersFetchRequested extends FollowersEvent {
  final String? userId;
  final bool refresh;
  final String? search;

  const FollowersFetchRequested({
    this.userId,
    this.refresh = false,
    this.search,
  });

  @override
  List<Object?> get props => [userId, refresh, search];
}

class FollowersLoadMoreRequested extends FollowersEvent {
  const FollowersLoadMoreRequested();
}

class FollowersSearchChanged extends FollowersEvent {
  final String query;

  const FollowersSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class FollowersToggleFollowRequested extends FollowersEvent {
  final String followerId;
  final bool isCurrentlyFollowing;

  const FollowersToggleFollowRequested({
    required this.followerId,
    required this.isCurrentlyFollowing,
  });

  @override
  List<Object?> get props => [followerId, isCurrentlyFollowing];
}

class FollowersToggleBookmarkRequested extends FollowersEvent {
  final String peerId;
  final bool isCurrentlyBookmarked;

  const FollowersToggleBookmarkRequested({
    required this.peerId,
    required this.isCurrentlyBookmarked,
  });

  @override
  List<Object?> get props => [peerId, isCurrentlyBookmarked];
}

class FollowersSendConnectionRequested extends FollowersEvent {
  final String peerId;

  const FollowersSendConnectionRequested(this.peerId);

  @override
  List<Object?> get props => [peerId];
}

class FollowersPeerFollowSynced extends FollowersEvent {
  final String peerId;
  final bool isFollowing;

  const FollowersPeerFollowSynced({
    required this.peerId,
    required this.isFollowing,
  });

  @override
  List<Object?> get props => [peerId, isFollowing];
}

class FollowersPeerBookmarkSynced extends FollowersEvent {
  final String peerId;
  final bool isBookmarked;

  const FollowersPeerBookmarkSynced({
    required this.peerId,
    required this.isBookmarked,
  });

  @override
  List<Object?> get props => [peerId, isBookmarked];
}

class FollowersPeerConnectionSynced extends FollowersEvent {
  final String peerId;
  final String connectionStatus;

  const FollowersPeerConnectionSynced({
    required this.peerId,
    required this.connectionStatus,
  });

  @override
  List<Object?> get props => [peerId, connectionStatus];
}
