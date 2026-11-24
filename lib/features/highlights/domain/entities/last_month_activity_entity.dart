import 'package:equatable/equatable.dart';
import '../utils/gratitude_script_filter_helper.dart';

class PeerActivityItem extends Equatable {
  final String peerId;
  final String peerName;
  final String photoUrl;
  final String company;
  final String designation;
  final String city;
  final String category;
  final int count;
  final double amount;

  const PeerActivityItem({
    this.peerId = '',
    required this.peerName,
    this.photoUrl = '',
    this.company = '',
    this.designation = '',
    this.city = '',
    this.category = '',
    this.count = 1,
    this.amount = 0.0,
  });

  PeerActivityItem copyWith({
    String? peerId,
    String? peerName,
    String? photoUrl,
    String? company,
    String? designation,
    String? city,
    String? category,
    int? count,
    double? amount,
  }) {
    return PeerActivityItem(
      peerId: peerId ?? this.peerId,
      peerName: peerName ?? this.peerName,
      photoUrl: photoUrl ?? this.photoUrl,
      company: company ?? this.company,
      designation: designation ?? this.designation,
      city: city ?? this.city,
      category: category ?? this.category,
      count: count ?? this.count,
      amount: amount ?? this.amount,
    );
  }

  @override
  List<Object?> get props => [
    peerId,
    peerName,
    photoUrl,
    company,
    designation,
    city,
    category,
    count,
    amount,
  ];
}

class LastMonthActivityEntity extends Equatable {
  final String userName;
  final String businessName;
  final String? category;
  final String? designation;
  final String? city;
  final String profilePhotoUrl;
  final String startDate;
  final String endDate;
  final int totalDays;
  final int p2pMeetings;
  final int dealsGiven;
  final int dealsReceived;
  final int referralsGiven;
  final int referralsReceived;
  final int testimonials;
  final int visitors;
  final int recommendedPeers;
  final int listedRequirements;
  final String p2pDisplayText;
  final String dealsReceivedDisplayText;
  final String dealsGivenDisplayText;
  final String referralsGivenDisplayText;
  final String testimonialsDisplayText;
  final String periodName;
  final String gratitudeStatement;
  final List<String>? checklist;
  final double? dealsGivenAmount;
  final double? dealsReceivedAmount;
  final double? totalBusinessDone;
  final Map<String, List<PeerActivityItem>>? activityPeers;

  const LastMonthActivityEntity({
    this.userName = '',
    this.businessName = '',
    this.category = '',
    this.designation = '',
    this.city = '',
    this.profilePhotoUrl = '',
    this.startDate = '',
    this.endDate = '',
    this.totalDays = 30,
    this.p2pMeetings = 0,
    this.dealsGiven = 0,
    this.dealsReceived = 0,
    this.referralsGiven = 0,
    this.referralsReceived = 0,
    this.testimonials = 0,
    this.visitors = 0,
    this.recommendedPeers = 0,
    this.listedRequirements = 0,
    this.p2pDisplayText = '',
    this.dealsReceivedDisplayText = '',
    this.dealsGivenDisplayText = '',
    this.referralsGivenDisplayText = '',
    this.testimonialsDisplayText = '',
    this.periodName = 'Last Month',
    this.gratitudeStatement = '',
    this.checklist = const [],
    this.dealsGivenAmount = 0.0,
    this.dealsReceivedAmount = 0.0,
    this.totalBusinessDone = 0.0,
    this.activityPeers = const {},
  });

  List<String> get effectiveChecklist {
    if (checklist != null && checklist!.isNotEmpty) {
      final sanitized = GratitudeScriptFilterHelper.filterAndSanitizeChecklist(
        checklist!,
        authorName: userName,
      );
      if (sanitized.isNotEmpty) return sanitized;
    }

    final items = <String>[];
    final Set<String> seenItems = {};

    void addUniqueItem(String text) {
      final clean = text.trim();
      if (clean.isEmpty) return;
      final key = clean.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      if (!seenItems.contains(key)) {
        seenItems.add(key);
        items.add(clean);
      }
    }

    void addActivitySection({
      required String actionPrefix,
      required String rawDisplayText,
      required int count,
      required String fallbackUnit,
    }) {
      final uniquePeers =
          extractUniquePeerNames(rawDisplayText, authorName: userName);

      if (uniquePeers.isNotEmpty) {
        final formattedNames = formatNamesList(uniquePeers);
        addUniqueItem('$actionPrefix $formattedNames');
      } else if (rawDisplayText.trim().isNotEmpty &&
          !GratitudeScriptFilterHelper.isPlaceholderItem(rawDisplayText)) {
        final sanitized = GratitudeScriptFilterHelper.sanitizeChecklistItem(
          rawDisplayText,
          authorName: userName,
        );
        if (sanitized != null && sanitized.isNotEmpty) {
          final firstWord = actionPrefix.toLowerCase().split(' ').first;
          if (!sanitized.toLowerCase().startsWith(firstWord)) {
            addUniqueItem('$actionPrefix $sanitized');
          } else {
            addUniqueItem(sanitized);
          }
        }
      } else if (count > 0) {
        addUniqueItem(
            '$actionPrefix $count $fallbackUnit${count > 1 ? 's' : ''}');
      }
    }

    // 1. P2P Collaboration Meetings
    addActivitySection(
      actionPrefix: 'Completed P2P collaboration meeting with',
      rawDisplayText: p2pDisplayText,
      count: p2pMeetings,
      fallbackUnit: 'peer',
    );

    // 2. Business Deals Given
    final formattedGivenAmt = formatCurrency(dealsGivenAmount ?? 0.0);
    final givenPrefix = formattedGivenAmt.isNotEmpty
        ? 'Given business deal worth $formattedGivenAmt to'
        : 'Given business deal to';
    addActivitySection(
      actionPrefix: givenPrefix,
      rawDisplayText: dealsGivenDisplayText,
      count: dealsGiven,
      fallbackUnit: 'peer',
    );

    // 3. Business Deals Received
    final formattedRecAmt = formatCurrency(dealsReceivedAmount ?? 0.0);
    final recPrefix = formattedRecAmt.isNotEmpty
        ? 'Received business deal worth $formattedRecAmt from'
        : 'Received business deal from';
    addActivitySection(
      actionPrefix: recPrefix,
      rawDisplayText: dealsReceivedDisplayText,
      count: dealsReceived,
      fallbackUnit: 'peer',
    );

    // 4. Referrals Given
    addActivitySection(
      actionPrefix: 'Passed business referral to',
      rawDisplayText: referralsGivenDisplayText,
      count: referralsGiven,
      fallbackUnit: 'peer',
    );

    // 5. Referrals Received
    if (referralsReceived > 0) {
      addUniqueItem(
          'Received $referralsReceived business referral${referralsReceived > 1 ? 's' : ''}');
    }

    // 6. Registered Visitors
    if (visitors > 0) {
      addUniqueItem(
          'Invited $visitors visitor${visitors > 1 ? 's' : ''} to circle meetings');
    }

    // 7. Testimonials Given
    addActivitySection(
      actionPrefix: 'Given peer testimonial to',
      rawDisplayText: testimonialsDisplayText,
      count: testimonials,
      fallbackUnit: 'peer',
    );

    // 8. Recommended Peers
    if (recommendedPeers > 0) {
      addUniqueItem(
          'Recommended $recommendedPeers trusted peer${recommendedPeers > 1 ? 's' : ''}');
    }

    // 9. Listed Requirements / Asks
    if (listedRequirements > 0) {
      addUniqueItem(
          'Listed $listedRequirements business requirement${listedRequirements > 1 ? 's' : ''}');
    }

    return items;
  }

  static List<String> extractUniquePeerNames(String text,
      {String authorName = ''}) {
    if (text.trim().isEmpty) return [];

    final cleaned = GratitudeScriptFilterHelper.stripTechnicalTags(text);
    final rawTokens = cleaned.split(RegExp(r'[,;\n•]'));
    final List<String> result = [];
    final Set<String> seen = {};

    for (var token in rawTokens) {
      var name = token.trim();
      name = name.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim();
      name = GratitudeScriptFilterHelper.cleanTrailingTestSlugs(name);

      if (name.isEmpty) continue;
      if (GratitudeScriptFilterHelper.isPlaceholderItem(name)) continue;

      final andParts = name.split(RegExp(r'\s+and\s+', caseSensitive: false));
      for (var sub in andParts) {
        var cleanSub = sub.trim();
        cleanSub = cleanSub.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim();
        if (cleanSub.isEmpty) continue;
        if (GratitudeScriptFilterHelper.isPlaceholderItem(cleanSub)) continue;

        if (authorName.isNotEmpty &&
            cleanSub.toLowerCase() == authorName.toLowerCase().trim()) {
          continue;
        }

        final key = cleanSub.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
        if (!seen.contains(key)) {
          seen.add(key);
          result.add(cleanSub);
        }
      }
    }

    return result;
  }

  static List<PeerActivityItem> extractPeerFrequencies(
    String text, {
    String authorName = '',
    double totalAmount = 0.0,
  }) {
    if (text.trim().isEmpty) return const [];
    final cleaned = GratitudeScriptFilterHelper.stripTechnicalTags(text);
    final rawTokens = cleaned.split(RegExp(r'[,;\n•]'));
    final Map<String, int> counts = {};
    final authorClean = authorName.trim().toLowerCase();

    for (var token in rawTokens) {
      var name = token.trim();
      name = name.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim();
      name = GratitudeScriptFilterHelper.cleanTrailingTestSlugs(name);
      if (name.isEmpty) continue;
      if (GratitudeScriptFilterHelper.isPlaceholderItem(name)) continue;

      final andParts = name.split(RegExp(r'\s+and\s+', caseSensitive: false));
      for (var sub in andParts) {
        var cleanSub = sub.trim();
        cleanSub = cleanSub.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim();
        cleanSub = cleanSub
            .replaceAll(
              RegExp(r'^(with\s+|to\s+|from\s+)', caseSensitive: false),
              '',
            )
            .trim();
        if (cleanSub.isEmpty) continue;
        if (GratitudeScriptFilterHelper.isPlaceholderItem(cleanSub)) continue;
        if (authorClean.isNotEmpty &&
            cleanSub.toLowerCase() == authorClean) {
          continue;
        }

        String? matchedKey;
        for (final k in counts.keys) {
          if (k.toLowerCase() == cleanSub.toLowerCase()) {
            matchedKey = k;
            break;
          }
        }
        if (matchedKey != null) {
          counts[matchedKey] = (counts[matchedKey] ?? 0) + 1;
        } else {
          counts[cleanSub] = 1;
        }
      }
    }

    return counts.entries.map((e) {
      return PeerActivityItem(
        peerName: e.key,
        count: e.value,
        amount: (totalAmount > 0 && counts.length == 1) ? totalAmount : 0.0,
      );
    }).toList();
  }

  static String formatCurrency(double amount) {
    if (amount <= 0) return '';
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} Lakh';
    }
    final formatted = amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))'),
          (m) => '${m[1]},',
        );
    return '₹$formatted';
  }

  static String formatNamesList(List<String> names) {
    if (names.isEmpty) return '';
    if (names.length == 1) return names[0];
    if (names.length == 2) return '${names[0]} and ${names[1]}';
    return '${names.sublist(0, names.length - 1).join(', ')}, and ${names.last}';
  }

  String buildFullScript() {
    final buffer = StringBuffer();
    buffer.writeln('Hello Peers,');
    if (userName.isNotEmpty) {
      if (businessName.isNotEmpty) {
        buffer.writeln('I am $userName representing $businessName.');
      } else {
        buffer.writeln('I am $userName.');
      }
    }
    buffer.writeln(
      'Here is my activity and collaboration summary for $periodName:',
    );
    if ((totalBusinessDone ?? 0.0) > 0) {
      buffer.writeln(
        'Generated ${formatCurrency(totalBusinessDone ?? 0.0)} in business collaborations with peers.',
      );
    }
    final items = effectiveChecklist;
    if (items.isNotEmpty) {
      for (final item in items) {
        buffer.writeln('• $item');
      }
    } else if (gratitudeStatement.isNotEmpty) {
      buffer.writeln(gratitudeStatement);
    }
    buffer.writeln(
      '\nThank you Peers for the support, referrals, collaboration, and opportunities!',
    );
    return buffer.toString().trim();
  }

  @override
  List<Object?> get props => [
    userName,
    businessName,
    category ?? '',
    designation ?? '',
    city ?? '',
    profilePhotoUrl,
    startDate,
    endDate,
    totalDays,
    p2pMeetings,
    dealsGiven,
    dealsReceived,
    referralsGiven,
    referralsReceived,
    testimonials,
    visitors,
    recommendedPeers,
    listedRequirements,
    p2pDisplayText,
    dealsReceivedDisplayText,
    dealsGivenDisplayText,
    referralsGivenDisplayText,
    testimonialsDisplayText,
    periodName,
    gratitudeStatement,
    checklist,
    dealsGivenAmount ?? 0.0,
    dealsReceivedAmount ?? 0.0,
    totalBusinessDone ?? 0.0,
    activityPeers ?? const {},
  ];
}
