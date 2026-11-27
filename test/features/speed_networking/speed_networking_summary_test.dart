import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/features/speed_networking/data/models/speed_networking_summary_model.dart';
import 'package:unity_app/features/speed_networking/domain/entities/peer_profile_entity.dart';
import 'package:unity_app/features/speed_networking/presentation/widgets/speed_networking_completed_view.dart';

void main() {
  test(
    'SpeedNetworkingSummaryModel parses real /summary payload metrics and peers_met',
    () {
      final payload = <String, dynamic>{
        'status': 'success',
        'success': true,
        'message': 'Session completed successfully',
        'data': {
          'completed': true,
          'has_met_all_peers': false,
          'message':
              'All speed networking rounds have concluded. Great conversations made!',
          'total_rounds': 0,
          'rounds_completed': 1,
          'total_interactions_count': 1,
          'qualifying_peers_count': 1,
          'life_impact': {
            'earned': 1,
            'total': 3,
            'balance_after': 3,
            'impact_score': 3,
            'impact_score_earned': 1,
            'score': 3,
            'impact': 1,
          },
          'life_impact_earned': 1,
          'life_impact_score': 3,
          'coins': {'earned': 3000, 'balance_after': 6000},
          'coins_earned': 3000,
          'peers_met_count': 1,
          'peers_met': [
            {
              'id': 'ff8d7856-f8a8-468c-99dc-7894b3854f44',
              'peer_id': 'PG31827363182736672',
              'name': 'Chirag Mali',
              'company': 'Peers Global',
              'designation': 'Member',
              'industry': 'Business & Entrepreneurship',
              'city': 'Ahmedabad',
              'round': 1,
              'interaction_duration_seconds': 155,
              'connection_status': 'none',
              'impact_score': 9,
              'p2p_meeting_id': '67747d87-91df-4dc9-8fd3-c3377cdd69bb',
              'creative_url':
                  'https://devunity.peersglobal.com/api/v1/files/01a21c74-1e8e-70dd-bf2f-9b48d8adcefd',
              'p2p_logged': true,
              'meeting_notes': 'Speed Collaboration Round 1 - test 2',
            },
          ],
          'interacted_peers': [
            {
              'id': 'ff8d7856-f8a8-468c-99dc-7894b3854f44',
              'peer_id': 'PG31827363182736672',
              'name': 'Chirag Mali',
              'company': 'Peers Global',
              'designation': 'Member',
              'industry': 'Business & Entrepreneurship',
              'city': 'Ahmedabad',
              'round': 1,
              'interaction_duration_seconds': 155,
              'connection_status': 'none',
              'impact_score': 9,
              'p2p_meeting_id': '67747d87-91df-4dc9-8fd3-c3377cdd69bb',
              'creative_url':
                  'https://devunity.peersglobal.com/api/v1/files/01a21c74-1e8e-70dd-bf2f-9b48d8adcefd',
              'p2p_logged': true,
              'meeting_notes': 'Speed Collaboration Round 1 - test 2',
            },
          ],
        },
      };

      final model = SpeedNetworkingSummaryModel.fromJson(payload);

      expect(model.completed, isTrue);
      expect(model.hasMetAllPeers, isFalse);
      expect(
        model.message,
        'All speed networking rounds have concluded. Great conversations made!',
      );
      expect(model.roundsCompleted, 1);
      expect(model.totalInteractionsCount, 1);
      expect(model.qualifyingPeersCount, 1);
      expect(model.lifeImpactEarned, 1);
      expect(model.coinsEarned, 3000);
      expect(model.peersMetCount, 1);
      expect(model.interactedPeers, hasLength(1));

      final peer = model.interactedPeers.first;
      expect(peer.id, 'ff8d7856-f8a8-468c-99dc-7894b3854f44');
      expect(peer.name, 'Chirag Mali');
      expect(peer.impactScore, 9);
      expect(peer.interactionDurationSeconds, 155);
      expect(peer.p2pLogged, isTrue);
      expect(peer.p2pMeetingId, '67747d87-91df-4dc9-8fd3-c3377cdd69bb');
      expect(
        peer.creativeUrl,
        'https://devunity.peersglobal.com/api/v1/files/01a21c74-1e8e-70dd-bf2f-9b48d8adcefd',
      );
      expect(peer.meetingNotes, 'Speed Collaboration Round 1 - test 2');
    },
  );

  testWidgets(
    'SpeedNetworkingCompletedView syncs hydrated peers after initial loading state',
    (tester) async {
      const peer = PeerProfileEntity(
        id: 'ff8d7856-f8a8-468c-99dc-7894b3854f44',
        name: 'Chirag Mali',
        designation: 'Member',
        company: 'Peers Global',
        avatarUrl: '',
        city: 'Ahmedabad',
        bio: '',
        industry: 'Business & Entrepreneurship',
        skills: [],
        connectionStatus: 'none',
        impactScore: 9,
        interactionDurationSeconds: 155,
        p2pLogged: true,
        meetingNotes: 'Speed Collaboration Round 1 - test 2',
      );

      // 1. Mount while summary is loading and peers list is empty
      await tester.pumpWidget(
        MaterialApp(
          home: SpeedNetworkingCompletedView(
            eventId: 'abf2062e-d5ec-4c27-8f00-f9f6a8bdd0a2',
            message: 'Loading...',
            roundsCompleted: 0,
            interactedPeers: const [],
            isLoadingSummary: true,
            onExit: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Loading your meeting summary...'), findsOneWidget);
      expect(find.text('Peers Joined (0)'), findsOneWidget);

      // 2. Rebuild with loaded /summary peers and backend metrics
      await tester.pumpWidget(
        MaterialApp(
          home: SpeedNetworkingCompletedView(
            eventId: 'abf2062e-d5ec-4c27-8f00-f9f6a8bdd0a2',
            message:
                'All speed networking rounds have concluded. Great conversations made!',
            roundsCompleted: 1,
            interactedPeers: const [peer],
            qualifyingPeersCount: 1,
            lifeImpactEarned: 1,
            coinsEarned: 3000,
            peersMetCount: 1,
            isLoadingSummary: false,
            onExit: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CHIRAG MALI'), findsOneWidget);
      expect(find.text('Peers Joined (1)'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('+3,000'), findsOneWidget);
      expect(find.text('Speed Collaboration Round 1 - test 2'), findsOneWidget);
    },
  );
}
