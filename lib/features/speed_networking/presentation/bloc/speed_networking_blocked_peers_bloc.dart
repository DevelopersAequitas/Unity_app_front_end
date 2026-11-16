import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/usecases/get_speed_networking_blocked_peers_usecase.dart';
import '../../domain/usecases/unblock_speed_networking_peer_usecase.dart';

abstract class SpeedNetworkingBlockedPeersEvent extends Equatable {
  const SpeedNetworkingBlockedPeersEvent();
  @override
  List<Object?> get props => [];
}

class LoadBlockedPeers extends SpeedNetworkingBlockedPeersEvent {
  const LoadBlockedPeers();
}

class UnblockSinglePeer extends SpeedNetworkingBlockedPeersEvent {
  final String peerId;
  const UnblockSinglePeer(this.peerId);
  @override
  List<Object?> get props => [peerId];
}

class UnblockAllPeers extends SpeedNetworkingBlockedPeersEvent {
  const UnblockAllPeers();
}

abstract class SpeedNetworkingBlockedPeersState extends Equatable {
  const SpeedNetworkingBlockedPeersState();
  @override
  List<Object?> get props => [];
}

class BlockedPeersLoading extends SpeedNetworkingBlockedPeersState {
  const BlockedPeersLoading();
}

class BlockedPeersLoaded extends SpeedNetworkingBlockedPeersState {
  final List<PeerProfileEntity> peers;
  const BlockedPeersLoaded(this.peers);
  @override
  List<Object?> get props => [peers];
}

class BlockedPeersError extends SpeedNetworkingBlockedPeersState {
  final String message;
  const BlockedPeersError(this.message);
  @override
  List<Object?> get props => [message];
}

class SpeedNetworkingBlockedPeersBloc
    extends Bloc<SpeedNetworkingBlockedPeersEvent, SpeedNetworkingBlockedPeersState> {
  final GetSpeedNetworkingBlockedPeersUseCase getBlockedPeersUseCase;
  final UnblockSpeedNetworkingPeerUseCase unblockPeerUseCase;

  SpeedNetworkingBlockedPeersBloc({
    required this.getBlockedPeersUseCase,
    required this.unblockPeerUseCase,
  }) : super(const BlockedPeersLoading()) {
    on<LoadBlockedPeers>(_onLoad);
    on<UnblockSinglePeer>(_onUnblockSingle);
    on<UnblockAllPeers>(_onUnblockAll);
  }

  Future<void> _onLoad(
    LoadBlockedPeers event,
    Emitter<SpeedNetworkingBlockedPeersState> emit,
  ) async {
    emit(const BlockedPeersLoading());
    try {
      final peers = await getBlockedPeersUseCase();
      emit(BlockedPeersLoaded(peers));
    } catch (e) {
      emit(BlockedPeersError(e.toString()));
    }
  }

  Future<void> _onUnblockSingle(
    UnblockSinglePeer event,
    Emitter<SpeedNetworkingBlockedPeersState> emit,
  ) async {
    final current = state;
    await unblockPeerUseCase(event.peerId);
    if (current is BlockedPeersLoaded) {
      final updated =
          current.peers.where((p) => p.id != event.peerId).toList();
      emit(BlockedPeersLoaded(updated));
    } else {
      add(const LoadBlockedPeers());
    }
  }

  Future<void> _onUnblockAll(
    UnblockAllPeers event,
    Emitter<SpeedNetworkingBlockedPeersState> emit,
  ) async {
    final current = state;
    if (current is BlockedPeersLoaded) {
      for (final peer in current.peers) {
        await unblockPeerUseCase(peer.id);
      }
      emit(const BlockedPeersLoaded([]));
    }
  }
}
