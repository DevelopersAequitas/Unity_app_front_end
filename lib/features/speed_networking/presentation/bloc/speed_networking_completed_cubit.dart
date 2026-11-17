import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../../../features/peers/domain/usecases/follow_user_usecase.dart';
import '../../../../features/peers/domain/usecases/get_member_profile_usecase.dart';
import '../../../../features/peers/domain/usecases/send_connection_request_usecase.dart';
import '../../../../features/peers/domain/usecases/unfollow_user_usecase.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../../domain/usecases/save_speed_networking_meeting_notes_usecase.dart';

class SpeedNetworkingCompletedState extends Equatable {
  final List<PeerProfileEntity> peers;
  final Set<String> requestedPeerIds;
  final Set<String> followingPeerIds;
  final Map<String, int> peerImpactScores;
  final Map<String, String> peerMeetingNotes;

  const SpeedNetworkingCompletedState({
    this.peers = const [],
    this.requestedPeerIds = const {},
    this.followingPeerIds = const {},
    this.peerImpactScores = const {},
    this.peerMeetingNotes = const {},
  });

  SpeedNetworkingCompletedState copyWith({
    List<PeerProfileEntity>? peers,
    Set<String>? requestedPeerIds,
    Set<String>? followingPeerIds,
    Map<String, int>? peerImpactScores,
    Map<String, String>? peerMeetingNotes,
  }) =>
      SpeedNetworkingCompletedState(
        peers: peers ?? this.peers,
        requestedPeerIds: requestedPeerIds ?? this.requestedPeerIds,
        followingPeerIds: followingPeerIds ?? this.followingPeerIds,
        peerImpactScores: peerImpactScores ?? this.peerImpactScores,
        peerMeetingNotes: peerMeetingNotes ?? this.peerMeetingNotes,
      );

  @override
  List<Object?> get props => [peers, requestedPeerIds, followingPeerIds, peerImpactScores, peerMeetingNotes];
}

class SpeedNetworkingCompletedCubit extends Cubit<SpeedNetworkingCompletedState> {
  final String eventId;
  final GetMemberProfileUseCase? getMemberProfileUseCase;
  final SaveSpeedNetworkingMeetingNotesUseCase? saveMeetingNotesUseCase;
  final SendConnectionRequestUseCase? sendConnectionRequestUseCase;
  final FollowUserUseCase? followUserUseCase;
  final UnfollowUserUseCase? unfollowUserUseCase;

  final Set<String> _locallyMutatedFollowIds = {};
  final Set<String> _locallyMutatedConnectIds = {};

  SpeedNetworkingCompletedCubit({
    required this.eventId,
    required List<PeerProfileEntity> initialPeers,
    this.getMemberProfileUseCase,
    this.saveMeetingNotesUseCase,
    this.sendConnectionRequestUseCase,
    this.followUserUseCase,
    this.unfollowUserUseCase,
  }) : super(_buildInitialState(initialPeers)) {
    loadMissingImpactScores(initialPeers);
  }

  static SpeedNetworkingCompletedState _buildInitialState(List<PeerProfileEntity> peers) {
    final notes = <String, String>{};
    final impacts = <String, int>{};
    final following = <String>{};
    final requested = <String>{};
    for (final p in peers) {
      if (p.id.isEmpty) continue;
      if (p.impactScore > 0) impacts[p.id] = p.impactScore;
      final note = p.meetingNotes?.trim() ?? '';
      if (note.isNotEmpty) notes[p.id] = note;
      if (p.isFollowing) following.add(p.id);
      final status = p.connectionStatus.toLowerCase().trim();
      if (status == 'pending' || status == 'pending_sent' || status == 'requested') {
        requested.add(p.id);
      }
    }
    return SpeedNetworkingCompletedState(
      peers: peers,
      requestedPeerIds: requested,
      followingPeerIds: following,
      peerImpactScores: impacts,
      peerMeetingNotes: notes,
    );
  }

  Future<void> loadMissingImpactScores(List<PeerProfileEntity> peers) async {
    final useCase = getMemberProfileUseCase;
    if (useCase == null) return;
    for (final peer in peers) {
      if (peer.id.isEmpty || peer.id.startsWith('demo_')) continue;
      try {
        final profile = await useCase(peer.id);
        if (isClosed) return;
        final updatedScores = Map<String, int>.from(state.peerImpactScores);
        if (profile.lifeImpactedCount > 0 || !updatedScores.containsKey(peer.id)) {
          updatedScores[peer.id] = profile.lifeImpactedCount;
        }
        final updatedFollowing = Set<String>.from(state.followingPeerIds);
        if (!_locallyMutatedFollowIds.contains(peer.id)) {
          if (profile.isFollowing) {
            updatedFollowing.add(peer.id);
          } else {
            updatedFollowing.remove(peer.id);
          }
        }
        final updatedRequested = Set<String>.from(state.requestedPeerIds);
        String resolvedStatus = peer.connectionStatus;
        final norm = profile.connectionStatus.toLowerCase().trim();
        if (profile.isConnected || norm == 'connected' || norm == 'accepted' || norm == 'approved') {
          resolvedStatus = 'connected';
          updatedRequested.remove(peer.id);
        } else if (!_locallyMutatedConnectIds.contains(peer.id)) {
          if (profile.isRequested || norm == 'pending' || norm == 'pending_sent' || norm == 'requested') {
            resolvedStatus = 'pending';
            updatedRequested.add(peer.id);
          }
        } else {
          resolvedStatus = 'pending';
          updatedRequested.add(peer.id);
        }
        final updatedPeers = state.peers.map((p) {
          if (p.id != peer.id) return p;
          return p.copyWith(
            impactScore: profile.lifeImpactedCount > 0 ? profile.lifeImpactedCount : p.impactScore,
            connectionStatus: resolvedStatus,
            isFollowing: updatedFollowing.contains(peer.id),
          );
        }).toList();
        emit(state.copyWith(
          peers: updatedPeers,
          peerImpactScores: updatedScores,
          followingPeerIds: updatedFollowing,
          requestedPeerIds: updatedRequested,
        ));
      } catch (_) {}
    }
  }

  Future<void> requestConnection(String peerId) async {
    if (peerId.isEmpty) return;
    _locallyMutatedConnectIds.add(peerId);
    final updatedPeers = state.peers
        .map((p) => p.id == peerId ? p.copyWith(connectionStatus: 'pending') : p)
        .toList();
    emit(state.copyWith(
      peers: updatedPeers,
      requestedPeerIds: {...state.requestedPeerIds, peerId},
    ));
    if (peerId.startsWith('demo_')) return;
    PeersEventBus.instance.emit(PeerConnectionRequestedEvent(peerId: peerId));
    try {
      await sendConnectionRequestUseCase?.call(peerId);
    } catch (_) {}
  }

  void markConnectionRequested(String peerId) =>
      emit(state.copyWith(requestedPeerIds: {...state.requestedPeerIds, peerId}));

  Future<bool> toggleFollow(String peerId) async {
    final updated = Set<String>.from(state.followingPeerIds);
    final added = !updated.remove(peerId);
    if (added) updated.add(peerId);
    _locallyMutatedFollowIds.add(peerId);
    emit(state.copyWith(followingPeerIds: updated));
    if (peerId.isEmpty || peerId.startsWith('demo_')) return added;
    PeersEventBus.instance.emit(PeerFollowToggledEvent(peerId: peerId, isFollowing: added));
    try {
      if (added) {
        await followUserUseCase?.call(peerId);
      } else {
        await unfollowUserUseCase?.call(peerId);
      }
    } catch (_) {
      if (!isClosed) {
        final reverted = Set<String>.from(state.followingPeerIds);
        if (added) {
          reverted.remove(peerId);
        } else {
          reverted.add(peerId);
        }
        emit(state.copyWith(followingPeerIds: reverted));
      }
      PeersEventBus.instance.emit(PeerFollowToggledEvent(peerId: peerId, isFollowing: !added));
      return !added;
    }
    return added;
  }

  Future<void> saveMeetingNotes({required PeerProfileEntity peer, required String notes}) async {
    final trimmed = notes.trim();
    final updatedNotes = Map<String, String>.from(state.peerMeetingNotes);
    if (trimmed.isEmpty) {
      updatedNotes.remove(peer.id);
    } else {
      updatedNotes[peer.id] = trimmed;
    }
    final updatedPeers = state.peers.map((p) => p.id == peer.id ? p.copyWith(meetingNotes: trimmed) : p).toList();
    emit(state.copyWith(peers: updatedPeers, peerMeetingNotes: updatedNotes));
    try {
      await saveMeetingNotesUseCase?.call(eventId: eventId, peerId: peer.id, notes: trimmed, p2pMeetingId: peer.p2pMeetingId);
    } catch (_) {}
  }
}
