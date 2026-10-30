import 'package:equatable/equatable.dart';

abstract class DeactivatedPostsEvent extends Equatable {
  const DeactivatedPostsEvent();

  @override
  List<Object?> get props => [];
}

class DeactivatedPostsFetchRequested extends DeactivatedPostsEvent {
  const DeactivatedPostsFetchRequested();
}

class DeactivatedPostsRefreshRequested extends DeactivatedPostsEvent {
  const DeactivatedPostsRefreshRequested();
}

class DeactivatedPostsLoadMoreRequested extends DeactivatedPostsEvent {
  const DeactivatedPostsLoadMoreRequested();
}

