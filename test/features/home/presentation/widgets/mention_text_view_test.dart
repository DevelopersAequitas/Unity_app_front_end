import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/features/home/presentation/widgets/mention_text_view.dart';
import 'package:unity_app/features/home/domain/entities/timeline_mention_entity.dart';

void main() {
  Widget buildTestWidget({
    required String text,
    List<TimelineMentionEntity> mentions = const [],
    int maxLines = 3,
    bool expandable = true,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 320,
          child: MentionTextView(
            text: text,
            mentions: mentions,
            maxLines: maxLines,
            expandable: expandable,
          ),
        ),
      ),
    );
  }

  testWidgets('renders short text without Show more button', (tester) async {
    await tester.pumpWidget(
      buildTestWidget(text: 'Short post description'),
    );

    expect(find.text('Short post description'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
  });

  testWidgets('renders Show more button for long text exceeding maxLines', (tester) async {
    const longText =
        'This is a very long post description that should definitely exceed three lines '
        'when rendered inside a constrained box of width 320 pixels. It contains plenty '
        'of sentences and details so that Flutter text painter triggers line wrapping.';

    await tester.pumpWidget(
      buildTestWidget(text: longText),
    );

    expect(find.text('Show more'), findsOneWidget);
    expect(find.text('Show less'), findsNothing);

    // Tap Show more to expand
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();

    expect(find.text('Show less'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);

    // Tap Show less to collapse back
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();

    expect(find.text('Show more'), findsOneWidget);
    expect(find.text('Show less'), findsNothing);
  });

  testWidgets('renders Show more button when text contains multiple newlines', (tester) async {
    const newlineText = 'Line 1\nLine 2\nLine 3\nLine 4\nLine 5';

    await tester.pumpWidget(
      buildTestWidget(text: newlineText),
    );

    expect(find.text('Show more'), findsOneWidget);

    // Tap Show more
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();

    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('renders mentions in UPPERCASE', (tester) async {
    const mentionText = 'Hello @John Doe and welcome to unity!';
    final mentions = [
      const TimelineMentionEntity(id: '123', name: 'John Doe'),
    ];

    await tester.pumpWidget(
      buildTestWidget(text: mentionText, mentions: mentions),
    );

    // Check that mention is rendered
    expect(find.textContaining('JOHN DOE', findRichText: true), findsOneWidget);
  });
}
