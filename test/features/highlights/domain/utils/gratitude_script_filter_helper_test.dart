import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/features/highlights/domain/utils/gratitude_script_filter_helper.dart';

void main() {
  group('GratitudeScriptFilterHelper', () {
    test('strips [sn_match:...] and other technical tags', () {
      const input =
          'I connected with Rahul Parmar in Speed Networking [sn_match:cc7a81cf-81f4-42f9-a2a1-0fe089100379]';
      final cleaned = GratitudeScriptFilterHelper.stripTechnicalTags(input);

      expect(cleaned, 'I connected with Rahul Parmar in Speed Networking');
      expect(cleaned.contains('sn_match'), isFalse);
    });

    test('drops placeholder items containing "one peer and another peer"', () {
      const input =
          'I connected one peer and another peer for a collaboration opportunity in Speed Networking 1-on-1 Meeting';
      expect(GratitudeScriptFilterHelper.isPlaceholderItem(input), isTrue);

      final result = GratitudeScriptFilterHelper.sanitizeChecklistItem(
        input,
        authorName: 'Chirag Mali',
      );
      expect(result, isNull);
    });

    test('rephrases "I connected <Author> and <Peer>" to "I connected with <Peer>"', () {
      const input =
          'I connected Chirag Mali and Rahul Parmar for a collaboration opportunity in Speed Networking Round 1';
      final rephrased = GratitudeScriptFilterHelper.rephraseConnection(
        input,
        'Chirag Mali',
      );

      expect(
        rephrased,
        'I connected with Rahul Parmar for a collaboration opportunity in Speed Networking Round 1',
      );
    });

    test('cleans test slugs like - qeqe and - wfwf', () {
      const input1 = 'Speed Networking Round 1 - qeqe';
      const input2 = 'Speed Networking Round 1 - wfwf';

      expect(
        GratitudeScriptFilterHelper.cleanTrailingTestSlugs(input1),
        'Speed Networking Round 1',
      );
      expect(
        GratitudeScriptFilterHelper.cleanTrailingTestSlugs(input2),
        'Speed Networking Round 1',
      );
    });

    test('processes and deduplicates the exact items from the user screenshot', () {
      final rawItems = [
        'I connected Chirag Mali and Rahul Parmar for a collaboration opportunity in Speed Networking Round 1 - qeqe [sn_match:cc7a81cf-81f4-42f9-a2a1-0fe089100379]',
        'I connected Chirag Mali and Rahul Parmar for a collaboration opportunity in Speed Networking Round 1 - wfwf [sn_match:db0e936f-81de-4b88-b77d-19ac1a359da8]',
        'I connected one peer and another peer for a collaboration opportunity in Speed Networking 1-on-1 Meeting',
      ];

      final filtered = GratitudeScriptFilterHelper.filterAndSanitizeChecklist(
        rawItems,
        authorName: 'Chirag Mali',
      );

      // The placeholder item is dropped.
      // The duplicate items are cleaned and collapsed into a single clean item!
      expect(filtered.length, 1);
      expect(
        filtered.first,
        'I connected with Rahul Parmar for a collaboration opportunity in Speed Networking Round 1',
      );
      expect(filtered.first.contains('sn_match'), isFalse);
      expect(filtered.first.contains('qeqe'), isFalse);
      expect(filtered.first.contains('wfwf'), isFalse);
    });

    test('cleans raw decimal amounts in currency strings', () {
      const input1 = 'In the last 30 days, I did business worth ₹ 4025006.00 with Peers.';
      const input2 = 'I recorded 5 business deal(s) in the last 30 days totalling ₹ 4025006.00.';

      expect(
        GratitudeScriptFilterHelper.cleanAmountDecimals(input1),
        'In the last 30 days, I did business worth ₹ 4025006 with Peers.',
      );
      expect(
        GratitudeScriptFilterHelper.cleanAmountDecimals(input2),
        'I recorded 5 business deal(s) in the last 30 days totalling ₹ 4025006.',
      );
    });
  });
}

