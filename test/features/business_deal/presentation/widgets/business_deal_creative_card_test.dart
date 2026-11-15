import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/features/business_deal/presentation/widgets/business_deal_creative_card.dart';

void main() {
  testWidgets('BusinessDealCreativeCard renders without overflow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 600,
            child: BusinessDealCreativeCard(
              myName: 'Chirag Mali',
              myCity: 'Ahmedabad',
              myCompanyName: 'Taskmate AI Private Limited',
              peerName: 'Rahul Parmar',
              peerCity: 'Surat',
              peerCompanyName: 'Parmar Infotech',
              dealValue: '4025006',
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(BusinessDealCreativeCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

