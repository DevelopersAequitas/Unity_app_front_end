/// Helper for sanitizing and filtering Monthly Impact / Gratitude Script data.
/// Removes technical backend match IDs (e.g. `[sn_match:...]`),
/// filters out unresolved placeholder dummy text (e.g. "one peer and another peer"),
/// deduplicates redundant entries, and rephrases third-person connection strings into natural first-person.
class GratitudeScriptFilterHelper {
  GratitudeScriptFilterHelper._();

  /// Filters and cleans a list of raw checklist items from the API.
  static List<String> filterAndSanitizeChecklist(
    List<String> rawItems, {
    String authorName = '',
  }) {
    final List<String> result = [];
    final Set<String> seen = {};

    for (final raw in rawItems) {
      final sanitized = sanitizeChecklistItem(raw, authorName: authorName);
      if (sanitized == null || sanitized.isEmpty) continue;

      // Deduplication key: normalized text without extra spaces/casing
      final key = sanitized.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      if (!seen.contains(key)) {
        seen.add(key);
        result.add(sanitized);
      }
    }

    return result;
  }

  /// Sanitizes a single checklist item string. Returns null if item should be dropped.
  static String? sanitizeChecklistItem(
    String raw, {
    String authorName = '',
  }) {
    var text = raw.trim();
    if (text.isEmpty) return null;

    // Strip leading bullets or list dashes
    text = text.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim();

    // 1. Drop placeholder / unresolved dummy items
    if (isPlaceholderItem(text)) {
      return null;
    }

    // 2. Strip technical tags (e.g. [sn_match:uuid], [match:uuid], [id:123], [uuid])
    text = stripTechnicalTags(text);

    // 3. Clean trailing test slugs (e.g. " - qeqe", " - wfwf", " - asdf", " - test")
    text = cleanTrailingTestSlugs(text);

    // 4. Rephrase third-person connection if author's name is in the string
    text = rephraseConnection(text, authorName);

    // 5. Final polish: whitespace, punctuation
    text = polishText(text);

    if (text.isEmpty || isPlaceholderItem(text)) {
      return null;
    }

    return text;
  }

  /// Identifies placeholder, dummy, or incomplete items that shouldn't appear in user scripts.
  static bool isPlaceholderItem(String text) {
    final lower = text.toLowerCase();
    return lower.contains('one peer and another peer') ||
        lower.contains('one peer') ||
        lower.contains('another peer') ||
        lower.contains('dummy peer') ||
        lower.contains('test peer') ||
        lower.contains('unknown peer') ||
        lower == 'unknown' ||
        lower.startsWith('unknown ') ||
        lower == 'null' ||
        lower == 'undefined' ||
        lower == 'n/a' ||
        lower.contains('peer a and peer b') ||
        lower.contains('[placeholder]') ||
        lower == 'placeholder' ||
        lower == 'dummy';
  }

  /// Strips technical bracketed tags such as `[sn_match:<uuid>]`, `[match:<id>]`, `[id:<id>]`,
  /// bracketed UUIDs, or internal metadata tags.
  static String stripTechnicalTags(String text) {
    var cleaned = text;

    // Remove [sn_match:...], [match:...], [tag:...], [key:value]
    cleaned = cleaned.replaceAll(RegExp(r'\[[a-zA-Z0-9_\-]+:[^\]]+\]'), '');

    // Remove standalone bracketed UUIDs like [cc7a81cf-81f4-42f9-a2a1-0fe089100379]
    cleaned = cleaned.replaceAll(
      RegExp(r'\[[0-9a-fA-F\-]{8,}\]'),
      '',
    );

    // Remove raw UUIDs if any remain unbracketed at the end
    cleaned = cleaned.replaceAll(
      RegExp(r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b'),
      '',
    );

    return cleaned.trim();
  }

  /// Removes test slugs or gibberish tags often added during testing rounds (e.g. " - qeqe", " - wfwf").
  static String cleanTrailingTestSlugs(String text) {
    var cleaned = text;

    // Remove known testing round slugs like " - qeqe", " - wfwf", " - asdf", " - test", " - demo", " - xyz"
    cleaned = cleaned.replaceAll(
      RegExp(
        r'\s*-\s*(?:qeqe|wfwf|asdf|qwerty|test|testing|xyz|abc|demo|sample)\b',
        caseSensitive: false,
      ),
      '',
    );

    // Remove trailing dangling hyphen or comma left after stripping tags
    cleaned = cleaned.replaceAll(RegExp(r'\s*[\-,:]\s*$'), '');

    return cleaned.trim();
  }

  /// Rephrases "I connected <Author> and <Peer>" to natural first-person: "I connected with <Peer>".
  static String rephraseConnection(String text, String authorName) {
    final cleanAuthor = authorName.trim();
    if (cleanAuthor.isEmpty) return text;

    final lowerAuthor = cleanAuthor.toLowerCase();

    // Match patterns like:
    // "I connected Person A and Person B for a collaboration opportunity..."
    // "Connected Person A and Person B for..."
    final match = RegExp(
      r'^(?:I\s+)?connected\s+([^,]+?)\s+and\s+([^,]+?)\s+(for\s+.*)$',
      caseSensitive: false,
    ).firstMatch(text.trim());

    if (match != null) {
      final p1 = match.group(1)?.trim() ?? '';
      final p2 = match.group(2)?.trim() ?? '';
      final rest = match.group(3)?.trim() ?? '';

      final isP1Author = p1.toLowerCase() == lowerAuthor ||
          lowerAuthor.contains(p1.toLowerCase()) ||
          p1.toLowerCase().contains(lowerAuthor);

      final isP2Author = p2.toLowerCase() == lowerAuthor ||
          lowerAuthor.contains(p2.toLowerCase()) ||
          p2.toLowerCase().contains(lowerAuthor);

      if (isP1Author && !isP2Author) {
        return 'I connected with $p2 $rest';
      } else if (isP2Author && !isP1Author) {
        return 'I connected with $p1 $rest';
      }
    }

    return text;
  }

  /// Cleans unformatted decimal amounts like `₹ 4025006.00` to `₹ 4025006`.
  static String cleanAmountDecimals(String text) {
    if (text.isEmpty) return text;
    return text.replaceAllMapped(RegExp(r'₹\s*([0-9]+)\.00\b'), (match) {
      return '₹ ${match.group(1)}';
    });
  }

  /// Normalizes whitespace and basic punctuation.
  static String polishText(String text) {
    var cleaned = text.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    // Clean trailing hyphens or colons
    cleaned = cleaned.replaceAll(RegExp(r'\s*[\-,:]\s*$'), '').trim();
    return cleaned;
  }
}

