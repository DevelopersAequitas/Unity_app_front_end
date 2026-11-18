import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/core/cache/cache_store.dart';
import 'package:unity_app/core/network/dio_client.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/core/services/agora_rtc_service.dart';
import 'package:unity_app/features/events/presentation/widgets/speed_networking_banner_card.dart';
import 'package:unity_app/features/highlights/domain/entities/introduced_peer_entity.dart';
import 'package:unity_app/features/home/domain/entities/timeline_item_entity.dart';
import 'package:unity_app/features/milestones/domain/entities/milestone_entity.dart';
import 'package:unity_app/features/peers/domain/entities/bookmarked_peers_result.dart';
import 'package:unity_app/features/peers/domain/entities/geo_peer_entity.dart';
import 'package:unity_app/features/peers/domain/entities/match_peer_entity.dart';
import 'package:unity_app/features/peers/domain/entities/peer_entity.dart';
import 'package:unity_app/features/peers/domain/entities/peer_request_entity.dart';
import 'package:unity_app/features/peers/domain/repositories/peers_repository.dart';
import 'package:unity_app/features/peers/domain/usecases/follow_user_usecase.dart';
import 'package:unity_app/features/peers/domain/usecases/get_member_profile_usecase.dart';
import 'package:unity_app/features/peers/domain/usecases/send_connection_request_usecase.dart';
import 'package:unity_app/features/peers/domain/usecases/unfollow_user_usecase.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';
import 'package:unity_app/features/speed_networking/data/datasources/speed_networking_remote_datasource.dart';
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
import 'package:unity_app/features/speed_networking/domain/usecases/get_speed_networking_event_details_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/get_speed_networking_summary_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/join_speed_networking_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/leave_speed_networking_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/save_speed_networking_meeting_notes_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/send_speed_networking_heartbeat_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/submit_speed_networking_match_action_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/unblock_speed_networking_peer_usecase.dart';
import 'package:unity_app/features/speed_networking/domain/usecases/verify_speed_networking_payment_usecase.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_bloc.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_blocked_peers_bloc.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_call_coordinator.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_event.dart';
import 'package:unity_app/features/speed_networking/presentation/bloc/speed_networking_state.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_blocked_peers_sheet.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_completed_view.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_lobby_card.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_lobby_rules_card.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_match_preview_view.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_peer_info_sheet.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_remote_video_view.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_round_finished_view.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_waiting_view.dart';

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
  SpeedNetworkingEventEntity? Function()? eventDetailsBuilder;

  final List<Map<String, String?>> recordedActions = [];
  final List<PeerProfileEntity> blockedPeers = [];
  final List<String> unblockedIds = [];
  final List<Map<String, String?>> savedNotes = [];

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
      eventDetailsBuilder?.call();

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

  @override
  Future<void> saveMeetingNotes({
    required String eventId,
    required String peerId,
    required String notes,
    String? p2pMeetingId,
  }) async {
    savedNotes.add({
      'eventId': eventId,
      'peerId': peerId,
      'notes': notes,
      'p2pMeetingId': p2pMeetingId,
    });
  }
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
    getEventDetailsUseCase: GetSpeedNetworkingEventDetailsUseCase(repo),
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

  test(
      'MatchPreview countdown expiration auto-connects peers instead of skipping',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final initialMatch = _match(
      channelId: 'ch_auto',
      peer: peerB,
      previewDurationSeconds: 2,
    );
    final repo = _FakeSpeedNetworkingRepository(joinResult: initialMatch);
    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect((bloc.state as SpeedNetworkingMatchPreview).secondsRemaining, 2);

    bloc.add(const MatchPreviewTimerTicked());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((bloc.state as SpeedNetworkingMatchPreview).secondsRemaining, 1);

    bloc.add(const MatchPreviewTimerTicked());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(
      repo.recordedActions.any(
        (a) => a['action'] == 'connect' && a['peerId'] == 'peer_b',
      ),
      isTrue,
    );
    expect(repo.recordedActions.any((a) => a['action'] == 'skip'), isFalse);
    expect(bloc.state, isA<SpeedNetworkingInCall>());
    expect(coordinator.joinedChannels, ['ch_auto']);

    await bloc.close();
  });

  testWidgets('Waiting view hides quick tip card and attendees count pill',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpeedNetworkingWaitingView(
            attendeesCount: 8,
            message: 'Searching for your match...',
            onLeave: () {},
          ),
        ),
      ),
    );

    expect(find.text('Finding Your Next Match'), findsOneWidget);
    expect(find.textContaining('peers active in session'), findsNothing);
    expect(find.text('Quick Tip for Founders'), findsNothing);
  });

  testWidgets(
      'MatchPreview shows Match Found card layout with Continue button text',
      (tester) async {
    final peerB = _peer('peer_b', 'Chirag Mali');
    await tester.pumpWidget(
      MaterialApp(
        home: SpeedNetworkingMatchPreviewView(
          peer: peerB,
          secondsRemaining: 11,
          onAccept: () {},
          onDecline: () {},
          onBlock: () {},
          onOpenBlockedPeers: () {},
          onLeave: () {},
        ),
      ),
    );

    expect(find.text('MATCH FOUND'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Skip (11s)'), findsOneWidget);
    expect(find.textContaining('Continue ('), findsNothing);
    expect(find.textContaining('Connect ('), findsNothing);
    expect(find.text('CHIRAG MALI'), findsOneWidget);
    expect(find.text('ACME INC'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Lobby card and rules card follow clean text without Paid/Free tags or emojis',
      (tester) async {
    final event = SpeedNetworkingEventEntity(
      id: 'sn_1',
      title: 'Founders Speed Collaboration',
      description: 'Connect with verified peers across chapters.',
      bannerUrl: '',
      status: 'live',
      roundDurationSeconds: 180,
      breakDurationSeconds: 20,
      totalRounds: 5,
      currentRound: 1,
      scheduledStartTime: '',
      actualStartTime: '',
      participantsCount: 12,
      isRegistered: true,
      isPaid: true,
      isFree: false,
      ticketPrice: 499,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                SpeedNetworkingLobbyCard(event: event),
                SpeedNetworkingLobbyRulesCard(event: event),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('LIVE NOW'), findsOneWidget);
    expect(find.textContaining('🔴'), findsNothing);
    expect(find.text('Paid'), findsNothing);
    expect(find.text('Free'), findsNothing);
    expect(find.textContaining('Starts in'), findsNothing);
    expect(find.textContaining('20s break'), findsNothing);
    expect(find.text('3m per round'), findsOneWidget);
    expect(find.text('How Speed Collaboration Works'), findsOneWidget);
    expect(find.textContaining('Instant Peer Matching'), findsOneWidget);
    expect(find.textContaining('Join the Live Pool'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test(
      'Two peers finishing a round stay in WaitingRoom until event end time passes',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final futureEndIso =
        DateTime.now().add(const Duration(minutes: 20)).toUtc().toIso8601String();
    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(
        channelId: 'ch_1',
        peer: peerB,
        matchStatus: 'in_call',
        myDecision: 'accepted',
        peerDecision: 'accepted',
        bothAccepted: true,
      ),
    );
    repo.eventDetailsBuilder = () => SpeedNetworkingEventEntity(
          id: 'ev_1',
          title: 'Founders Networking',
          description: '',
          bannerUrl: '',
          status: 'live',
          roundDurationSeconds: 180,
          breakDurationSeconds: 20,
          totalRounds: 5,
          currentRound: 1,
          scheduledStartTime: DateTime.now()
              .subtract(const Duration(minutes: 5))
              .toUtc()
              .toIso8601String(),
          actualStartTime: '',
          scheduledEndTime: futureEndIso,
          participantsCount: 2,
          isRegistered: true,
        );
    repo.nextMatchBuilder = () => const SpeedNetworkingMatchEntity(
          eventId: 'ev_1',
          title: 'Founders Networking',
          currentRound: 1,
          totalRounds: 5,
          roundDurationSeconds: 180,
          breakDurationSeconds: 20,
          remainingSeconds: 0,
          channelId: '',
          agoraToken: '',
          isBreakRound: false,
          isWaiting: false,
          hasMetAllPeers: true,
          completed: true,
          message: 'You have met all currently online peers.',
        );

    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingInCall>());

    // Complete round 1 with Peer B
    bloc.add(const RoundEnded());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingRoundFinished>());

    // Tap Find Next Peer before event end time -> stays in WaitingRoom even when backend sends completed/hasMetAllPeers
    bloc.add(const NextMatchRequested());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingWaitingRoom>());
    expect(
      (bloc.state as SpeedNetworkingWaitingRoom).message,
      'Looking for new peers to join this Speed Collaboration...',
    );

    // Even if heartbeat returns the already-met Peer B or hasMetAllPeers before end time, remain in WaitingRoom
    repo.heartbeatBuilder = (_) => SpeedNetworkingHeartbeatEntity(
          activeAttendeesCount: 2,
          hasActiveMatch: true,
          match: _match(channelId: 'ch_repeat', peer: peerB),
          lastHeartbeatAt: DateTime.now().toIso8601String(),
        );
    bloc.add(const HeartbeatTriggered());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingWaitingRoom>());

    // When backend signals event itself has ended, transition cleanly to Completed
    repo.heartbeatBuilder = (_) => SpeedNetworkingHeartbeatEntity(
          activeAttendeesCount: 2,
          hasActiveMatch: false,
          match: const SpeedNetworkingMatchEntity(
            eventId: 'ev_1',
            title: 'Founders Networking',
            currentRound: 1,
            totalRounds: 5,
            roundDurationSeconds: 180,
            breakDurationSeconds: 20,
            remainingSeconds: 0,
            channelId: '',
            agoraToken: '',
            isBreakRound: false,
            isWaiting: false,
            hasMetAllPeers: true,
            completed: true,
            status: 'event_ended',
            message: 'Event time has ended.',
          ),
          lastHeartbeatAt: DateTime.now().toIso8601String(),
        );
    bloc.add(const HeartbeatTriggered());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingCompleted>());
    expect(
      (bloc.state as SpeedNetworkingCompleted)
          .interactedPeers
          .map((p) => p.id),
      contains('peer_b'),
    );

    await bloc.close();
  });

  test(
      'Skipping peers loops them repeatedly when no other peers exist before event ends',
      () async {
    final peerB = _peer('peer_b', 'Peer B');
    final peerC = _peer('peer_c', 'Peer C');
    final futureEndIso =
        DateTime.now().add(const Duration(minutes: 20)).toUtc().toIso8601String();
    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(channelId: 'ch_1', peer: peerB),
    );
    repo.eventDetailsBuilder = () => SpeedNetworkingEventEntity(
          id: 'ev_1',
          title: 'Founders Networking',
          description: '',
          bannerUrl: '',
          status: 'live',
          roundDurationSeconds: 180,
          breakDurationSeconds: 20,
          totalRounds: 5,
          currentRound: 1,
          scheduledStartTime: DateTime.now()
              .subtract(const Duration(minutes: 5))
              .toUtc()
              .toIso8601String(),
          actualStartTime: '',
          scheduledEndTime: futureEndIso,
          participantsCount: 3,
          isRegistered: true,
        );

    var nextCalls = 0;
    repo.nextMatchBuilder = () {
      nextCalls++;
      if (nextCalls == 1) {
        return _match(channelId: 'ch_2', peer: peerC);
      }
      return _match(channelId: '', peer: null, isWaiting: true);
    };

    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_b');

    // Skip Peer B -> gets Peer C
    bloc.add(const DeclineMatchedPeer());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_c');

    // Skip Peer C -> backend has no unskipped peers (isWaiting) -> loops back to Peer B
    bloc.add(const DeclineMatchedPeer());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_b');

    // Skip Peer B again -> loops back to Peer C
    bloc.add(const DeclineMatchedPeer());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_c');

    await bloc.close();
  });

  test(
      'SyncBlockedPeers removes peers blocked via Blocked Peers screen from current preview',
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
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_b');

    // Simulate blocking Peer B externally from the Blocked Peers screen
    await repo.blockPeer(peerId: 'peer_b', peerProfile: peerB);
    bloc.add(const SyncBlockedPeers());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<SpeedNetworkingMatchPreview>());
    expect((bloc.state as SpeedNetworkingMatchPreview).peer.id, 'peer_c');

    await bloc.close();
  });

  testWidgets(
      'BlockedPeers full screen renders Block More Peers, Unblock Peer, and multi-select sheet blocks selected peers',
      (tester) async {
    final peerB = _peer('peer_b', 'Peer B');
    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(channelId: 'ch_1', peer: peerB),
    );
    await repo.blockPeer(peerId: 'peer_b', peerProfile: peerB);

    final directoryPeers = <PeerEntity>[
      const PeerEntity(
        id: 'peer_b',
        displayName: 'Peer B',
        designation: 'Founder',
        companyName: 'Acme Inc',
        city: 'Mumbai',
      ),
      const PeerEntity(
        id: 'peer_c',
        displayName: 'Aarav Patel',
        designation: 'CTO',
        companyName: 'ScaleLabs',
        city: 'Ahmedabad',
      ),
      const PeerEntity(
        id: 'peer_d',
        displayName: 'Meera Shah',
        designation: 'Product Lead',
        companyName: 'FinStack',
        city: 'Bengaluru',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<SpeedNetworkingBlockedPeersBloc>(
          create: (_) => SpeedNetworkingBlockedPeersBloc(
            getBlockedPeersUseCase: GetSpeedNetworkingBlockedPeersUseCase(repo),
            unblockPeerUseCase: UnblockSpeedNetworkingPeerUseCase(repo),
            blockPeerUseCase: BlockSpeedNetworkingPeerUseCase(repo),
          )..add(const LoadBlockedPeers()),
          child: SpeedNetworkingBlockedPeersSheet(
            loadPeersOverride: ({String? search}) async {
              if (search == null || search.isEmpty) return directoryPeers;
              return directoryPeers
                  .where(
                    (p) => p.displayName
                        .toLowerCase()
                        .contains(search.toLowerCase()),
                  )
                  .toList();
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Blocked Peers'), findsOneWidget);
    expect(find.text('Block More'), findsOneWidget);
    expect(find.text('Unblock All'), findsOneWidget);
    expect(find.text('Unblock Peer'), findsOneWidget);
    expect(find.text('Peer B'), findsOneWidget);

    // Open Block More bottom sheet
    await tester.tap(find.text('Block More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Block Peers from Directory'), findsOneWidget);
    expect(find.text('Select Peers to Block'), findsOneWidget);
    expect(find.text('Aarav Patel'), findsOneWidget);
    expect(find.text('Meera Shah'), findsOneWidget);
    // Already-blocked Peer B must be excluded from directory selector
    expect(find.text('Peer B'), findsOneWidget);

    await tester.tap(find.text('Aarav Patel'));
    await tester.pump();
    await tester.tap(find.text('Meera Shah'));
    await tester.pump();

    expect(find.text('Block Selected Peers (2)'), findsOneWidget);
    await tester.tap(find.text('Block Selected Peers (2)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 3));

    expect(
      repo.blockedPeers.map((p) => p.id),
      containsAll(['peer_b', 'peer_c', 'peer_d']),
    );
    expect(find.text('Aarav Patel'), findsOneWidget);
    expect(find.text('Meera Shah'), findsOneWidget);
  });

  testWidgets(
      'SpeedNetworkingBannerCard shows only LIVE NOW, event title, Join button without extra text or image container box',
      (tester) async {
    final now = DateTime.now().toUtc();
    final liveEvent = SpeedNetworkingEventEntity(
      id: 'sn_live_1',
      title: 'Founders Connect Live',
      description: 'Live networking',
      bannerUrl: '',
      status: 'live',
      roundDurationSeconds: 180,
      breakDurationSeconds: 20,
      totalRounds: 5,
      currentRound: 1,
      scheduledStartTime: now.subtract(const Duration(minutes: 5)).toIso8601String(),
      actualStartTime: now.subtract(const Duration(minutes: 5)).toIso8601String(),
      scheduledEndTime: now.add(const Duration(minutes: 25)).toIso8601String(),
      participantsCount: 10,
      isRegistered: true,
    );

    SpeedNetworkingEventEntity? openedEvent;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpeedNetworkingBannerCard(
            fetchActiveEventOverride: () async => liveEvent,
            onJoinTapOverride: (_, event) async {
              openedEvent = event;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('LIVE NOW'), findsOneWidget);
    expect(find.text('Founders Connect Live'), findsOneWidget);
    expect(find.text('Join'), findsOneWidget);
    expect(find.textContaining('1-on-1 Video Match'), findsNothing);
    expect(find.textContaining('1-on-1 Fast-Track'), findsNothing);
    expect(find.textContaining('Rounds'), findsNothing);
    expect(find.text('Join Lobby'), findsNothing);

    final imageWidget = find.byType(Image);
    expect(imageWidget, findsOneWidget);
    // Ensure Image is not wrapped inside a Container box
    final ancestorContainers = find.ancestor(
      of: imageWidget,
      matching: find.byType(Container),
    );
    // Only the outer banner Container card wraps the Row, not an inner image box container
    expect(ancestorContainers, findsOneWidget);

    await tester.tap(find.text('Join'));
    await tester.pump();

    expect(openedEvent?.id, 'sn_live_1');
  });

  testWidgets(
      'SpeedNetworkingCompletedView shows AppBar event name, aligned totals, peer list without overflow, Give Referral and Meeting Notes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final peerB = _peer('peer_b', 'Rahul Parmar');
    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(channelId: 'ch_1', peer: peerB),
    );
    PeerEntity? referralPeerArg;

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          AppRoutes.addReferral: (ctx) {
            final args = ModalRoute.of(ctx)?.settings.arguments;
            if (args is PeerEntity) referralPeerArg = args;
            return const Scaffold(body: Text('Add Referral Destination'));
          },
        },
        home: SpeedNetworkingCompletedView(
          eventId: 'ev_101',
          eventTitle: 'Founders Collaboration Night',
          message: 'Done',
          roundsCompleted: 1,
          interactedPeers: [peerB],
          saveMeetingNotesUseCase: SaveSpeedNetworkingMeetingNotesUseCase(repo),
          onExit: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Founders Collaboration Night'), findsOneWidget);
    expect(find.text('PEERS GLOBAL • COLLABORATION COMPLETED'), findsNothing);
    expect(find.text('Peers Joined'), findsOneWidget);
    expect(find.text('Lives Impacted'), findsOneWidget);
    expect(find.text('Coins Earned'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('+5'), findsNothing);
    expect(find.text('Peers Joined (1)'), findsOneWidget);
    expect(find.text('RAHUL PARMAR'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('Mumbai'), findsOneWidget);
    expect(find.text('Founder · Acme Inc'), findsOneWidget);
    expect(find.text('Tech'), findsOneWidget);
    expect(find.text('GIVE REFERRAL'), findsOneWidget);
    expect(find.text('MEETING NOTES'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border_outlined), findsNothing);
    expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
    expect(tester.takeException(), isNull);

    // Save meeting notes for peerB
    await tester.tap(find.text('MEETING NOTES'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(
      find.byType(TextField),
      'Follow up on distribution partnership.',
    );
    await tester.tap(find.text('Save Notes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));

    expect(
      repo.savedNotes.any(
        (n) =>
            n['eventId'] == 'ev_101' &&
            n['peerId'] == 'peer_b' &&
            n['notes'] == 'Follow up on distribution partnership.',
      ),
      isTrue,
    );
    expect(find.text('Follow up on distribution partnership.'), findsOneWidget);
    expect(find.text('EDIT NOTES'), findsOneWidget);

    // Tap GIVE REFERRAL -> opens AddReferral route with PeerEntity pre-filled
    await tester.tap(find.text('GIVE REFERRAL'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Add Referral Destination'), findsOneWidget);
    expect(referralPeerArg?.id, 'peer_b');
    expect(referralPeerArg?.displayName, 'Rahul Parmar');
  });

  testWidgets('SpeedNetworkingRoundFinishedView hides break options',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SpeedNetworkingRoundFinishedView(
          lastMetPeer: _peer('peer_b', 'Rahul Parmar'),
          currentRound: 1,
          totalRounds: 0,
          onFindNextMatch: () {},
          onTakeBreak: (_) {},
          onLeave: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Find Next Peer'), findsOneWidget);
    expect(find.text('Need a Breather?'), findsNothing);
    expect(find.text('5 Min Break'), findsNothing);
    expect(find.text('10 Min Break'), findsNothing);
    expect(find.textContaining('take a break'), findsNothing);
  });

  testWidgets(
      'SpeedNetworkingCompletedView calls Connect and Follow/Unfollow APIs directly without PeersBloc',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final peersRepo = _FakePeersRepository(
      profile: const ProfileEntity(
        id: 'peer_b',
        displayName: 'Rahul Parmar',
        lifeImpactedCount: 42,
        isFollowing: false,
        isConnected: false,
        isRequested: false,
        connectionStatus: 'none',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SpeedNetworkingCompletedView(
          eventId: 'ev_102',
          eventTitle: 'Founders Night',
          message: 'Done',
          roundsCompleted: 1,
          interactedPeers: [_peer('peer_b', 'Rahul Parmar')],
          getMemberProfileUseCase: GetMemberProfileUseCase(peersRepo),
          sendConnectionRequestUseCase: SendConnectionRequestUseCase(peersRepo),
          followUserUseCase: FollowUserUseCase(peersRepo),
          unfollowUserUseCase: UnfollowUserUseCase(peersRepo),
          onExit: () {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('42'), findsOneWidget);
    expect(find.text('CONNECT'), findsOneWidget);
    expect(find.text('FOLLOW'), findsOneWidget);

    await tester.tap(find.text('CONNECT'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(peersRepo.requestedConnectionIds, ['peer_b']);
    expect(find.text('REQUESTED'), findsOneWidget);

    await tester.tap(find.text('FOLLOW'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(peersRepo.followedUserIds, ['peer_b']);
    expect(find.text('FOLLOWING'), findsOneWidget);

    await tester.tap(find.text('FOLLOWING'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(peersRepo.unfollowedUserIds, ['peer_b']);
    expect(find.text('FOLLOW'), findsOneWidget);
  });

  test(
      'SpeedNetworkingRemoteDataSourceImpl excludes skipped peers from summary and history',
      () async {
    final cache = _InMemoryCacheStore();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    final client = DioClient(cacheStore: cache, customDio: dio);
    dio.httpClientAdapter = _FakeSpeedNetworkingHttpAdapter();
    final ds = SpeedNetworkingRemoteDataSourceImpl(client);

    await ds.joinEvent('ev_skip_test');
    await ds.submitMatchAction(
      eventId: 'ev_skip_test',
      action: 'skip',
      peerId: 'peer_skipped',
      channelId: 'ch_skip',
    );
    await ds.submitMatchAction(
      eventId: 'ev_skip_test',
      action: 'connect',
      peerId: 'peer_connected',
      channelId: 'ch_conn',
    );

    final summary = await ds.getSummary('ev_skip_test');
    expect(summary.interactedPeers.map((p) => p.id).toList(), ['peer_connected']);

    final history = await ds.getHistory();
    expect(history.length, 1);
    final evPeers = history.first['interacted_peers'] as List;
    expect(evPeers.length, 1);
    expect((evPeers.first as Map)['id'], 'peer_connected');
  });

  test(
      'SpeedNetworkingBloc tracks call duration: <120s sets p2pLogged=false, >=120s sets p2pLogged=true',
      () async {
    final peerShort = _peer('peer_short', 'Short Peer');
    final peerLong = _peer('peer_long', 'Long Peer');
    var callIdx = 0;

    final repo = _FakeSpeedNetworkingRepository(
      joinResult: _match(
        channelId: 'ch_short',
        peer: peerShort,
        matchStatus: 'in_call',
        myDecision: 'accepted',
        peerDecision: 'accepted',
        bothAccepted: true,
      ),
    );
    repo.nextMatchBuilder = () {
      callIdx++;
      if (callIdx == 1) {
        return _match(
          channelId: 'ch_long',
          peer: peerLong,
          matchStatus: 'in_call',
          myDecision: 'accepted',
          peerDecision: 'accepted',
          bothAccepted: true,
        );
      }
      return const SpeedNetworkingMatchEntity(
        eventId: 'ev_1',
        title: 'Founders Networking',
        currentRound: 2,
        totalRounds: 5,
        roundDurationSeconds: 180,
        breakDurationSeconds: 20,
        remainingSeconds: 0,
        channelId: '',
        agoraToken: '',
        isBreakRound: false,
        isWaiting: false,
        hasMetAllPeers: true,
        completed: true,
        status: 'event_ended',
      );
    };

    final coordinator = _FakeCallCoordinator();
    final bloc = _buildBloc(repo, coordinator);

    // 1. First call ends after 30s (< 120s)
    bloc.add(const JoinSpeedNetworkingSession('ev_1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingInCall>());
    for (int i = 0; i < 30; i++) {
      bloc.add(const CallTimerTicked());
    }
    bloc.add(const RoundEnded());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingRoundFinished>());
    final afterShort = bloc.state as SpeedNetworkingRoundFinished;
    final recordedShort =
        afterShort.interactedPeers.firstWhere((p) => p.id == 'peer_short');
    expect(recordedShort.interactionDurationSeconds, 30);
    expect(recordedShort.p2pLogged, isFalse);
    expect(recordedShort.isQualifiedForRewards, isFalse);

    // 2. Second call lasts 125s (>= 120s)
    bloc.add(const NextMatchRequested());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingInCall>());
    for (int i = 0; i < 125; i++) {
      bloc.add(const CallTimerTicked());
    }
    bloc.add(const RoundEnded());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<SpeedNetworkingRoundFinished>());
    final afterLong = bloc.state as SpeedNetworkingRoundFinished;
    final recordedLong =
        afterLong.interactedPeers.firstWhere((p) => p.id == 'peer_long');
    expect(recordedLong.interactionDurationSeconds, 125);
    expect(recordedLong.p2pLogged, isTrue);
    expect(recordedLong.isQualifiedForRewards, isTrue);

    await bloc.close();
  });

  testWidgets(
      'SpeedNetworkingCompletedView and LobbyRulesCard gate <2min rewards and show normal note',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final shortPeer = _peer('peer_short', 'Short Peer')
        .copyWith(interactionDurationSeconds: 45, p2pLogged: false);
    final longPeer = _peer('peer_long', 'Long Peer')
        .copyWith(interactionDurationSeconds: 150, p2pLogged: true);

    await tester.pumpWidget(
      MaterialApp(
        home: SpeedNetworkingCompletedView(
          eventId: 'ev_2min',
          eventTitle: 'Founders Night',
          message: 'Done',
          roundsCompleted: 2,
          interactedPeers: [shortPeer, longPeer],
          onExit: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('2'), findsOneWidget); // Peers Joined = 2
    expect(find.text('+1'), findsOneWidget); // Only 1 qualified >= 120s
    expect(find.text('+3,000'), findsOneWidget); // Only 1 * 3,000 Coins
    expect(
      find.text(
        'Note: A minimum 2-minute connection is required to log a P2P meeting and earn Life Impact and Coins.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SpeedNetworkingLobbyRulesCard(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text(
        'Note: A minimum 2-minute connection is required to log a P2P meeting and earn Life Impact and Coins.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'SpeedNetworkingPeerInfoSheet shows full PeerCard details and SpeedNetworkingRemoteVideoView shows large avatar and name when camera is off',
      (tester) async {
    final incompletePeer = const PeerProfileEntity(
      id: 'peer_cam',
      name: 'Chirag Mali',
      designation: '',
      company: '',
      avatarUrl: '',
      city: '',
      bio: '',
      industry: '',
      skills: [],
      connectionStatus: 'none',
      impactScore: 0,
    );
    final peersRepo = _FakePeersRepository(
      profile: const ProfileEntity(
        id: 'peer_cam',
        displayName: 'Chirag Mali',
        designation: 'Technical Consultant',
        companyName: 'Peers Global',
        businessCategory: 'Information Technology',
        city: ProfileCityEntity(name: 'Ahmedabad'),
        lifeImpactedCount: 318,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              SpeedNetworkingRemoteVideoView(
                remoteUid: 42,
                isRemoteVideoMuted: true,
                channelId: 'ch_cam',
                peer: incompletePeer,
                agoraService: AgoraRtcService(),
              ),
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: SpeedNetworkingPeerInfoSheet(
                  peer: incompletePeer,
                  getMemberProfileUseCase: GetMemberProfileUseCase(peersRepo),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Bottom overlay card shows PeerCard-aligned details
    expect(find.text('CHIRAG MALI'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('Ahmedabad'), findsOneWidget);
    expect(find.text('Technical Consultant · Peers Global'), findsOneWidget);
    expect(find.text('Information Technology'), findsOneWidget);
    expect(find.text('318'), findsOneWidget);

    // Center camera-off view shows larger avatar + name + status without duplicate role text
    expect(find.text('Chirag Mali'), findsOneWidget);
    expect(find.text('Camera is turned off'), findsOneWidget);
    expect(find.textContaining('Technical Consultant •'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _InMemoryCacheStore implements CacheStore {
  final Map<String, Map<String, dynamic>> _boxes = {};

  @override
  Future<void> clear(String boxName) async => _boxes.remove(boxName);

  @override
  Future<void> delete(String boxName, String key) async =>
      _boxes[boxName]?.remove(key);

  @override
  Future<T?> get<T>(String boxName, String key) async =>
      _boxes[boxName]?[key] as T?;

  @override
  Future<Map<String, dynamic>> getAll(String boxName) async =>
      Map<String, dynamic>.from(_boxes[boxName] ?? const {});

  @override
  Future<bool> has(String boxName, String key) async =>
      _boxes[boxName]?.containsKey(key) ?? false;

  @override
  Future<void> init() async {}

  @override
  Future<void> set(String boxName, String key, dynamic value) async {
    _boxes.putIfAbsent(boxName, () => {})[key] = value;
  }

  @override
  Future<void> setWithExpiry(
    String boxName,
    String key,
    dynamic value, {
    required Duration ttl,
  }) async =>
      set(boxName, key, value);
}

class _FakeSpeedNetworkingHttpAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    Map<String, dynamic> body = {'success': true, 'data': {}};

    if (path.endsWith('/join')) {
      body = {
        'status': 'success',
        'data': {
          'event_id': 'ev_skip_test',
          'title': 'Founders Collaboration',
          'channel_id': 'ch_skip',
          'match_status': 'preview',
          'both_accepted': false,
          'peer': {'id': 'peer_skipped', 'name': 'Skipped Peer'},
          'interacted_peers': [
            {'id': 'peer_skipped', 'name': 'Skipped Peer'},
          ],
        },
      };
    } else if (path.endsWith('/match-action')) {
      final data = options.data is Map ? options.data as Map : const {};
      final action = data['action']?.toString();
      final pid = data['peer_id']?.toString();
      if (action == 'skip') {
        body = {
          'status': 'success',
          'data': {
            'event_id': 'ev_skip_test',
            'channel_id': 'ch_skip',
            'match_status': 'skipped',
            'both_accepted': false,
            'peer': {'id': pid, 'name': 'Skipped Peer'},
            'interacted_peers': [
              {'id': 'peer_skipped', 'name': 'Skipped Peer'},
            ],
          },
        };
      } else {
        body = {
          'status': 'success',
          'data': {
            'event_id': 'ev_skip_test',
            'channel_id': 'ch_conn',
            'match_status': 'connected',
            'both_accepted': true,
            'peer': {'id': pid, 'name': 'Connected Peer'},
          },
        };
      }
    } else if (path.endsWith('/summary')) {
      body = {
        'status': 'success',
        'data': {
          'completed': true,
          'rounds_completed': 2,
          'total_interactions_count': 2,
          'interacted_peers': [
            {'id': 'peer_skipped', 'name': 'Skipped Peer'},
            {'id': 'peer_connected', 'name': 'Connected Peer'},
          ],
        },
      };
    } else if (path.endsWith('/history')) {
      body = {
        'status': 'success',
        'data': [
          {
            'id': 'ev_skip_test',
            'event_id': 'ev_skip_test',
            'title': 'Founders Collaboration',
            'interacted_peers': [
              {'id': 'peer_skipped', 'name': 'Skipped Peer'},
              {'id': 'peer_connected', 'name': 'Connected Peer'},
            ],
          },
          {
            'id': 'ev_only_skipped',
            'event_id': 'ev_only_skipped',
            'title': 'Only Skipped Event',
            'interacted_peers': [
              {'id': 'peer_s2', 'name': 'Declined Peer', 'status': 'skipped'},
            ],
          },
        ],
      };
    }

    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

class _FakePeersRepository implements PeersRepository {
  final ProfileEntity profile;
  final List<String> requestedConnectionIds = [];
  final List<String> followedUserIds = [];
  final List<String> unfollowedUserIds = [];

  _FakePeersRepository({required this.profile});

  @override
  Future<ProfileEntity> getMemberProfile(String memberId) async => profile;

  @override
  Future<void> sendConnectionRequest(String memberId) async =>
      requestedConnectionIds.add(memberId);

  @override
  Future<void> followUser(String userId) async => followedUserIds.add(userId);

  @override
  Future<void> unfollowUser(String userId) async =>
      unfollowedUserIds.add(userId);

  @override
  Future<void> acceptConnectionRequest(String requesterId) async {}

  @override
  Future<bool> blockPeer(String peerId, {String reason = 'Spam messages'}) async =>
      true;

  @override
  Future<void> cancelSentConnectionRequest(String requestId) async {}

  @override
  Future<void> declineConnectionRequest(String memberId) async {}

  @override
  Future<List<PeerEntity>> getAllPeers({
    int page = 1,
    int limit = 20,
    String? search,
    String? sort,
  }) async =>
      const [];

  @override
  Future<List<Map<String, dynamic>>> getBlockedPeers() async => const [];

  @override
  Future<BookmarkedPeersResult> getBookmarkedPeers({
    int page = 1,
    int limit = 15,
  }) async =>
      const BookmarkedPeersResult(
        peers: [],
        total: 0,
        currentPage: 1,
        lastPage: 1,
      );

  @override
  Future<List<PeerEntity>> getCachedAllPeers() async => const [];

  @override
  Future<List<PeerEntity>> getCachedBookmarkedPeers() async => const [];

  @override
  Future<List<PeerRequestEntity>> getCachedConnectionRequests() async =>
      const [];

  @override
  Future<List<MatchPeerEntity>> getCachedMatches() async => const [];

  @override
  Future<List<PeerEntity>> getCachedMyConnections() async => const [];

  @override
  Future<List<GeoPeerEntity>> getCachedNearbyPeers() async => const [];

  @override
  Future<List<PeerRequestEntity>> getCachedSentConnectionRequests() async =>
      const [];

  @override
  Future<List<PeerRequestEntity>> getConnectionRequests({
    int page = 1,
    int limit = 20,
  }) async =>
      const [];

  @override
  Future<List<MatchPeerEntity>> getMatchPeers() async => const [];

  @override
  Future<List<IntroducedPeerEntity>> getMemberIntroducedPeers(
    String memberId,
  ) async =>
      const [];

  @override
  Future<List<TimelineItemEntity>> getMemberPosts(
    String memberId, {
    int page = 1,
  }) async =>
      const [];

  @override
  Future<List<PeerEntity>> getMyConnections({
    int page = 1,
    int limit = 20,
    String? search,
  }) async =>
      const [];

  @override
  Future<List<GeoPeerEntity>> getNearbyPeers({
    int page = 1,
    int limit = 20,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async =>
      const [];

  @override
  Future<List<BadgeDetailEntity>> getPeerBadges(String peerId) async =>
      const [];

  @override
  Future<bool> getPeerBlockStatus(String peerId) async => false;

  @override
  Future<List<PeerRequestEntity>> getSentConnectionRequests({
    int page = 1,
    int limit = 20,
  }) async =>
      const [];

  @override
  Future<void> removeConnection(String memberId) async {}

  @override
  Future<void> togglePeerBookmark(
    String memberId,
    bool isCurrentlyBookmarked,
  ) async {}

  @override
  Future<bool> unblockPeer(String peerId) async => true;
}
