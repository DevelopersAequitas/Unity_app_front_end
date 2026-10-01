import 'package:equatable/equatable.dart';

abstract class ProfileViewsEvent extends Equatable {
  const ProfileViewsEvent();

  @override
  List<Object?> get props => [];
}

class ProfileViewsFetchRequested extends ProfileViewsEvent {
  final bool refresh;
  final String? search;

  const ProfileViewsFetchRequested({this.refresh = false, this.search});

  @override
  List<Object?> get props => [refresh, search];
}

class ProfileViewsLoadMoreRequested extends ProfileViewsEvent {
  const ProfileViewsLoadMoreRequested();
}

class ProfileViewsSearchChanged extends ProfileViewsEvent {
  final String query;

  const ProfileViewsSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class ProfileViewsToggleFollowRequested extends ProfileViewsEvent {
  final String peerId;
  final bool isCurrentlyFollowing;

  const ProfileViewsToggleFollowRequested({
    required this.peerId,
    required this.isCurrentlyFollowing,
  });

  @override
  List<Object?> get props => [peerId, isCurrentlyFollowing];
}

class ProfileViewsToggleBookmarkRequested extends ProfileViewsEvent {
  final String peerId;
  final bool isCurrentlyBookmarked;

  const ProfileViewsToggleBookmarkRequested({
    required this.peerId,
    required this.isCurrentlyBookmarked,
  });

  @override
  List<Object?> get props => [peerId, isCurrentlyBookmarked];
}

class ProfileViewsSendConnectionRequested extends ProfileViewsEvent {
  final String peerId;

  const ProfileViewsSendConnectionRequested(this.peerId);

  @override
  List<Object?> get props => [peerId];
}

class ProfileViewsPeerFollowSynced extends ProfileViewsEvent {
  final String peerId;
  final bool isFollowing;

  const ProfileViewsPeerFollowSynced({
    required this.peerId,
    required this.isFollowing,
  });

  @override
  List<Object?> get props => [peerId, isFollowing];
}

class ProfileViewsPeerBookmarkSynced extends ProfileViewsEvent {
  final String peerId;
  final bool isBookmarked;

  const ProfileViewsPeerBookmarkSynced({
    required this.peerId,
    required this.isBookmarked,
  });

  @override
  List<Object?> get props => [peerId, isBookmarked];
}

class ProfileViewsPeerConnectionSynced extends ProfileViewsEvent {
  final String peerId;
  final String connectionStatus;

  const ProfileViewsPeerConnectionSynced({
    required this.peerId,
    required this.connectionStatus,
  });

  @override
  List<Object?> get props => [peerId, connectionStatus];
}
