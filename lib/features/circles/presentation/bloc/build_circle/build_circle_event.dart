import 'package:equatable/equatable.dart';
import '../../../domain/entities/user_circle_request_entity.dart';

abstract class BuildCircleEvent extends Equatable {
  const BuildCircleEvent();

  @override
  List<Object?> get props => [];
}

class BuildCircleInitialDataRequested extends BuildCircleEvent {
  const BuildCircleInitialDataRequested();
}

class BuildCircleSubmitRequested extends BuildCircleEvent {
  final Map<String, dynamic> payload;

  const BuildCircleSubmitRequested(this.payload);

  @override
  List<Object?> get props => [payload];
}

class BuildCircleDetailRequested extends BuildCircleEvent {
  final String id;

  const BuildCircleDetailRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class BuildCircleUpdatePeersRequested extends BuildCircleEvent {
  final String id;
  final List<RecommendedPeerEntity> peers;

  const BuildCircleUpdatePeersRequested({
    required this.id,
    required this.peers,
  });

  @override
  List<Object?> get props => [id, peers];
}

class BuildCircleCancelRequested extends BuildCircleEvent {
  final String id;

  const BuildCircleCancelRequested(this.id);

  @override
  List<Object?> get props => [id];
}

