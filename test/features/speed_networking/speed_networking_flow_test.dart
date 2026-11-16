import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/core/services/agora_rtc_service.dart';
import 'package:unity_app/features/speed_networking/data/models/speed_networking_match_model.dart';
import 'package:unity_app/features/speed_networking/domain/entities/peer_profile_entity.dart';
import 'package:unity_app/features/speed_networking/domain/entities/speed_networking_event_entity.dart';
import 'package:unity_app/features/speed_networking/domain/entities/speed_networking_heartbeat_entity.dart';
import 'package:unity_app/features/speed_networking/domain/entities/speed_networking_match_entity.dart';
import 'package:unity_app/features/speed_networking/domain/entities/speed_networking_summary_entity.dart';
import 'package:unity_app/features/speed_networking/domain/repositories/speed_networking_repository.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/block_speed_networking_peer_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/get_next_speed_networking_match_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/get_speed_networking_blocked_peers_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/get_speed_networking_summary_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/join_speed_networking_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/leave_speed_networking_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/send_speed_networking_heartbeat_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/submit_speed_networking_match_action_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/unblock_speed_networking_peer_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/verify_speed_networking_payment_usecase.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_bloc.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_call_coordinator.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_event.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_state.dart';

PeerProfileEntity _peer(String id, String name) => PeerProfileEntity(
      id: id,
      name: name,
      designation: 'Founder',
      company: 'Acme Inc',
      avatarUrl: '',
      city: 'Mumbai',
      bio: 'Building products',
      industry: 'Tech',
      skills: const ['SaaS'],
      connectionStatus: 'none',
    );

SpeedNetworkingMatchEntity _match({
  required String channelId,
  required PeerProfileEntity? peer,
  String matchStatus = 'preview',
  String myDecision = 'pending',
  String peerDecision = 'pending',
  bool bothAccepted = false,
  bool isWaiting = false,
  int previewDurationSeconds = 15,
}) =>
    SpeedNetworkingMatchEntity(
      eventId: 'ev_1',
      title: 'Founders Networking',
      currentRound: 1,
      totalRounds: 5,
      roundDurationSeconds: 180,
      breakDurationSeconds: 20,
      remainingSeconds: 180,
      channelId: channelId,
      agoraToken: 'tok_$channelId',
      isBreakRound: false,
      isWaiting: isWaiting,
      hasMetAllPeers: false,
      completed: false,
      peer: peer,
      matchId: 'match_$channelId',
      matchStatus: matchStatus,
      myDecision: myDecision,
      peerDecision: peerDecision,
      bothAccepted: bothAccepted,
      previewDurationSeconds: previewDurationSeconds,
    );

class _FakeCallCoordinator extends SpeedNetworkingCallCoordinator {
  final List<String> joinedChannels = [];
  int leaveCount = 0;

  _FakeCallCoordinator() : super(AgoraRtcService());

  @override
  Future<void> init({
    String? appId,
    required void Function(int uid) onUserJoined,
    required void Function() onUserLeft,
    required void Function(int uid, bool muted) onRemoteVideoMuted,
  }) async {}

  @override
  Future<void> join(String channelId, String token) async {
    joinedChannels.add(channelId);
  }

  @override
  Future<void> leave() async {
    leaveCount++;
  }

  @override
  void dispose() {}
}

class _FakeSpeedNetworkingRepository implements SpeedNetworkingRepository {
  SpeedNetworkingMatchEntity joinResult;
  SpeedNetworkingMatchEntity Function()? nextMatchBuilder;
  SpeedNetworkingMatchEntity? Function(String action, String peerId)?
      matchActionBuilder;
  SpeedNetworkingHeartbeatEntity Function(String? userStatus)? heartbeatBuilder;

  final List<Map<String, String?>> recordedActions = [];
  final List<PeerProfileEntity> blockedPeers = [];
  final List<String> unblockedIds = [];

  _FakeSpeedNetworkingRepository({required this.joinResult});

  @override
  Future<SpeedNetworkingMatchEntity> joinEvent(String eventId) async =>
      joinResult;

  @override
  Future<SpeedNetworkingMatchEntity> getNextMatch(String eventId) async {
    if (nextMatchBuilder != null) return nextMatchBuilder!();
    return _match(channelId: '', peer: null, isWaiting: true);
  }

  @override
  Future<SpeedNetworkingMatchEntity?> submitMatchAction({
    required String eventId,
    required String action,
    required String peerId,
    String? channelId,
    String? matchId,
    String? reason,
  }) async {
    recordedActions.add({
      'action': action,
      'peerId': peerId,
      'channelId': channelId,
      'matchId': matchId,
    });
    if (matchActionBuilder != null) {
      return matchActionBuilder!(action, peerId);
    }
    return null;
  }

  @override
  Future<SpeedNetworkingHeartbeatEntity> sendHeartbeat(
    String eventId, {
    String? userStatus,
    int? breakRemainingSeconds,
  }) async {
    if (heartbeatBuilder != null) return heartbeatBuilder!(userStatus);
    return SpeedNetworkingHeartbeatEntity(
      activeAttendeesCount: 4,
      hasActiveMatch: false,
      lastHeartbeatAt: DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<List<PeerProfileEntity>> getBlockedPeers() async =>
      List.unmodifiable(blockedPeers);

  @override
  Future<void> blockPeer({
    required String peerId,
    String? eventId,
    String? reason,
    PeerProfileEntity? peerProfile,
  }) async {
    if (!blockedPeers.any((p) => p.id == peerId)) {
      blockedPeers.add(peerProfile ?? _peer(peerId, 'Peer $peerId'));
    }
  }

  @override
  Future<void> unblockPeer(String peerId) async {
    unblockedIds.add(peerId);
    blockedPeers.removeWhere((p) => p.id == peerId);
  }

  @override
  Future<void> leaveEvent(String eventId) async {}

  @override
  Future<SpeedNetworkingSummaryEntity> getSummary(String eventId) async =>
      const SpeedNetworkingSummaryEntity(
        completed: true,
        hasMetAllPeers: false,
        message: 'Done',
        totalRounds: 1,
        roundsCompleted: 1,
        totalInteractionsCount: 1,
        interactedPeers: [],
      );

  @override
  Future<SpeedNetworkingEventEntity?> getActiveEvent() async => null;

  @override
  Future<SpeedNetworkingEventEntity?> getEventDetails(String eventId) async =>
      null;

  @override
  Future<bool> verifyPayment({
    required String eventId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async =>
      true;

  @override
  Future<Map<String, dynamic>> registerEvent(String eventId) async => {};

  @override
  Future<List<Map<String, dynamic>>> getHistory({
    int page = 1,
    int perPage = 15,
  }) async =>
      const [];
}

SpeedNetworkingBloc _buildBloc(
  _FakeSpeedNetworkingRepository repo,
  _FakeCallCoordinator coordinator,
) {
  return SpeedNetworkingBloc(
    joinUseCase: JoinSpeedNetworkingUseCase(repo),
    heartbeatUseCase: SendSpeedNetworkingHeartbeatUseCase(repo),
    nextMatchUseCase: GetNextSpeedNetworkingMatchUseCase(repo),
    leaveUseCase: LeaveSpeedNetworkingUseCase(repo),
    verifyPaymentUseCase: VerifySpeedNetworkingPaymentUseCase(repo),
    getSummaryUseCase: GetSpeedNetworkingSummaryUseCase(repo),
    submitMatchActionUseCase: SubmitSpeedNetworkingMatchActionUseCase(repo),
    getBlockedPeersUseCase: GetSpeedNetworkingBlockedPeersUseCase(repo),
    blockSpeedNetworkingPeerUseCase: BlockSpeedNetworkingPeerUseCase(repo),
    unblockSpeedNetworkingPeerUseCase: UnblockSpeedNetworkingPeerUseCase(repo),
    coordinator: coordinator,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'requestPermissions') {
        return <int, int>{1: 1, 7: 1};
      }
      if (call.method == 'checkPermissionStatus') {
        return 1;
      }
      return null;
    });
  });

  test('SpeedNetworkingMatchModel.fromJson parses preview and handshake fields',
      () {
    final model = SpeedNetworkingMatchModel.fromJson({
      'event_id': 'ev_1',
      'match_id': 'm_99',
      'channel_id': 'ch_99',
      'match_status': 'preview',
      'my_decision': 'accepted',
      'peer_decision': 'pending',
      'both_accepted': false,
      'preview_duration_seconds': 20,
      'peer': {'id': 'u_2', 'name': 'Riya Sharma'},
    });

    expect(model.matchId, 'm_99');
    expect(model.channelId, 'ch_99');
    expect(model.matchStatus, 'preview');
    expect(model.myDecision, 'accepted');
    expect(model.peerDecision, 'pending');
    expect(model.bothAccepted, isFalse);
    expect(model.previewDurationSeconds, 20);
    expect(model.peer?.id, 'u_2');
    expect(model.peer?.name, 'Riya Sharma');
  });

  test(
      'Joining enters MatchPreview, Connect waits until 2nd peer accepts, then enters InCall',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final initialMatch = _match(channelId: 'ch_1', peer: peerB);
    final repo = _FakeSpeedNetworkingRepository(joinResult: initialMatch);
    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    final previewState = bloc.state as SpeedNetworkingMatchPreview;
    expect(previewState.peer.id, 'peer_b');
    expect(previewState.isAcceptedByMe, isFalse);
    expect(coordinator.joinedChannels, isEmpty);

    // Peer A taps Connect; backend still pending for Peer B
    bloc.add(const AcceptMatchedPeer());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(
      repo.recordedActions.any(
        (a) => a['action'] == 'connect' && a['peerId'] == 'peer_b',
      ),
      isTrue,
    );
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect((bloc.state as SpeedNetworkingMatchPreview).isAcceptedByMe, isTrue);
    expect(coordinator.joinedChannels, ['ch_1']);

    // Peer B accepts and joins Agora channel -> RemoteUserJoined fires
    bloc.add(const RemoteUserJoined(202));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<SpeedNetworkingInCall>());
    final inCall = bloc.state as SpeedNetworkingInCall;
    expect(inCall.match.peer?.id, 'peer_b');
    expect(inCall.remoteUid, 202);

    await bloc.close();
  });

  test('Connect transitions immediately when backend confirms bothAccepted',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final initialMatch = _match(channelId: 'ch_2', peer: peerB);
    final repo = _FakeSpeedNetworkingRepository(joinResult: initialMatch)
      ..matchActionBuilder = (action, peerId) {
        if (action == 'connect') {
          return _match(
            channelId: 'ch_2',
            peer: peerB,
            matchStatus: 'in_call',
            myDecision: 'accepted',
            peerDecision: 'accepted',
            bothAccepted: true,
          );
        }
        return null;
      };
    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());

    bloc.add(const AcceptMatchedPeer());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<SpeedNetworkingInCall>());
    expect(coordinator.joinedChannels, ['ch_2']);

    await bloc.close();
  });

  test('Skip sends skip action and fetches next match without recording peer',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final peerC = _peer('peer_c', 'Peer C');
    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(channelId: 'ch_1', peer: peerB),
    )..nextMatchBuilder = () => _match(channelId: 'ch_2', peer: peerC);

    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      (bloc.state as SpeedNetworkingMatchPreview).peer.id,
      'peer_b',
    );

    bloc.add(const DeclineMatchedPeer());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(
      repo.recordedActions.any(
        (a) => a['action'] == 'skip' && a['peerId'] == 'peer_b',
      ),
      isTrue,
    );
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect(
      (bloc.state as SpeedNetworkingMatchPreview).peer.id,
      'peer_c',
    );

    await bloc.close();
  });

  test(
      'Block scopes to Speed Networking, blocks future matches, and Unblock restores',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final peerC = _peer('peer_c', 'Peer C');
    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(channelId: 'ch_1', peer: peerB),
    )..nextMatchBuilder = () => _match(channelId: 'ch_2', peer: peerC);

    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());

    // Block Peer B
    bloc.add(BlockAndSkipPeer(peer: peerB));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(repo.blockedPeers.map((p) => p.id), contains('peer_b'));
    expect(
      repo.recordedActions.any(
        (a) => a['action'] == 'block' && a['peerId'] == 'peer_b',
      ),
      isTrue,
    );
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect(
      (bloc.state as SpeedNetworkingMatchPreview).peer.id,
      'peer_c',
    );

    // Even if backend somehow returned blocked peerB in nextMatch, client filters it
    repo.nextMatchBuilder = () => _match(channelId: 'ch_9', peer: peerB);
    bloc.add(const NextMatchRequested());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingWaitingRoom>());

    // Unblock Peer B -> eligible again
    bloc.add(const UnblockPeerFromMatching('peer_b'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(repo.unblockedIds, contains('peer_b'));
    expect(repo.blockedPeers, isEmpty);

    bloc.add(const NextMatchRequested());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_b');

    await bloc.close();
  });
}
