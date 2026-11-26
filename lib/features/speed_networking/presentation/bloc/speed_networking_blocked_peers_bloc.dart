import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/usecases/block_speed_networking_peer_usecase.dart';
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

class BlockSelectedPeers extends SpeedNetworkingBlockedPeersEvent {
  final List<PeerProfileEntity> peers;
  const BlockSelectedPeers(this.peers);
  @override
  List<Object?> get props => [peers];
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
  final BlockSpeedNetworkingPeerUseCase? blockPeerUseCase;
  StreamSubscription<PeerBusEvent>? _busSubscription;

  SpeedNetworkingBlockedPeersBloc({
    required this.getBlockedPeersUseCase,
    required this.unblockPeerUseCase,
    this.blockPeerUseCase,
  }) : super(const BlockedPeersLoading()) {
    on<LoadBlockedPeers>(_onLoad);
    on<UnblockSinglePeer>(_onUnblockSingle);
    on<UnblockAllPeers>(_onUnblockAll);
    on<BlockSelectedPeers>(_onBlockSelected);

    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (event is PeerBlockedEvent || event is PeerUnblockedEvent) {
        add(const LoadBlockedPeers());
      }
    });
  }

  @override
  Future<void> close() {
    _busSubscription?.cancel();
    return super.close();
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

  Future<void> _onBlockSelected(
    BlockSelectedPeers event,
    Emitter<SpeedNetworkingBlockedPeersState> emit,
  ) async {
    if (event.peers.isEmpty) return;
    final current = state;
    for (final peer in event.peers) {
      if (peer.id.isEmpty) continue;
      try {
        await blockPeerUseCase?.call(
          peerId: peer.id,
          reason: 'Blocked for Speed Collaboration events',
          peerProfile: peer,
        );
      } catch (_) {}
    }

    try {
      final refreshed = await getBlockedPeersUseCase();
      emit(BlockedPeersLoaded(refreshed));
    } catch (_) {
      final existing = current is BlockedPeersLoaded
          ? current.peers
          : const <PeerProfileEntity>[];
      final existingIds = existing.map((p) => p.id).toSet();
      final merged = <PeerProfileEntity>[
        ...event.peers.where((p) => p.id.isNotEmpty && !existingIds.contains(p.id)),
        ...existing,
      ];
      emit(BlockedPeersLoaded(merged));
    }
  }
}
