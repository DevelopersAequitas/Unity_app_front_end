import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/features/business_deal/presentation/bloc/business_deals_event.dart';
import 'package:unity_app/features/business_deal/presentation/bloc/business_deals_state.dart';
import 'package:unity_app/features/business_deal/presentation/widgets/add_business_deal_fab.dart';
import 'package:unity_app/features/testimonials/presentation/bloc/testimonials_event.dart';
import 'package:unity_app/features/testimonials/presentation/bloc/testimonials_state.dart';
import 'package:unity_app/features/testimonials/presentation/widgets/add_testimonial_fab.dart';
import 'package:unity_app/features/referrals/presentation/bloc/referrals_event.dart';
import 'package:unity_app/features/referrals/presentation/bloc/referrals_state.dart';
import 'package:unity_app/features/referrals/presentation/widgets/add_referral_fab.dart';
import 'package:unity_app/features/p2p_meetings/presentation/widgets/add_p2p_meeting_fab.dart';

void main() {
  group('Default Active Tabs', () {
    test('BusinessDealsState defaults to received tab', () {
      const state = BusinessDealsState();
      expect(state.activeTab, BusinessDealTab.received);
    });

    test('TestimonialsState defaults to received tab', () {
      const state = TestimonialsState();
      expect(state.activeTab, TestimonialTab.received);
    });

    test('ReferralsState defaults to received tab', () {
      const state = ReferralsState();
      expect(state.activeTab, ReferralTab.received);
    });
  });

  group('Extended FABs with Text and Icons', () {
    testWidgets('AddBusinessDealFab renders text "Add Business Deal"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: AddBusinessDealFab(onTap: () {}),
          ),
        ),
      );

      expect(find.text('Add Business Deal'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    });

    testWidgets('AddTestimonialFab renders text "Add Testimonial"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: AddTestimonialFab(onTap: () {}),
          ),
        ),
      );

      expect(find.text('Add Testimonial'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    });

    testWidgets('AddReferralFab renders text "Send Referral"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: AddReferralFab(onTap: () {}),
          ),
        ),
      );

      expect(find.text('Send Referral'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    });

    testWidgets('AddP2pMeetingFab renders "Log P2P Meeting" and "Schedule P2P Meeting"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: AddP2pMeetingFab(
              label: 'Log P2P Meeting',
              icon: Icons.add_rounded,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Log P2P Meeting'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: AddP2pMeetingFab(
              label: 'Schedule P2P Meeting',
              icon: Icons.calendar_month_rounded,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Schedule P2P Meeting'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);
    });
  });
}

