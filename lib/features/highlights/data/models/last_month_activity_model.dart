import 'package:unity_app/features/highlights/domain/utils/gratitude_script_filter_helper.dart';

import '../../domain/entities/last_month_activity_entity.dart';

class LastMonthActivityModel {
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

  const LastMonthActivityModel({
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

  factory LastMonthActivityModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? {};
    final period = json['period'] as Map<String, dynamic>? ?? {};
    final activities = json['activities'] as Map<String, dynamic>? ?? {};

    int getCount(String key) {
      final act = activities[key];
      if (act is Map<String, dynamic>) {
        return (act['count'] ?? 0) as int;
      }
      return (json[key] ?? 0) as int;
    }

    String getDisplayText(String key) {
      final act = activities[key];
      if (act is Map<String, dynamic>) {
        final direct = act['display_text']?.toString();
        if (direct != null && direct.trim().isNotEmpty) {
          return direct.trim();
        }
        final related = act['related_items'];
        if (related is List && related.isNotEmpty) {
          final relatedTexts = <String>[];
          for (final r in related) {
            if (r is Map<String, dynamic>) {
              final dt =
                  r['display_text']?.toString() ??
                  r['name']?.toString() ??
                  r['peer_name']?.toString();
              if (dt != null && dt.trim().isNotEmpty) {
                relatedTexts.add(dt.trim());
              }
            } else if (r != null && r.toString().trim().isNotEmpty) {
              relatedTexts.add(r.toString().trim());
            }
          }
          if (relatedTexts.isNotEmpty) return relatedTexts.join(', ');
        }
        final peers = act['peers'] ?? act['users'] ?? act['items'];
        if (peers is List && peers.isNotEmpty) {
          final peerNames = <String>[];
          for (final p in peers) {
            if (p is Map<String, dynamic>) {
              final name =
                  p['name']?.toString() ??
                  p['display_name']?.toString() ??
                  p['peer_name']?.toString();
              if (name != null && name.trim().isNotEmpty) {
                peerNames.add(name.trim());
              }
            } else if (p != null && p.toString().trim().isNotEmpty) {
              peerNames.add(p.toString().trim());
            }
          }
          if (peerNames.isNotEmpty) return peerNames.join(', ');
        }
      }
      return '';
    }

    final p2p = getCount('p2p_meetings');
    final dealsRec = getCount('business_deals_received');
    final dealsGiv = getCount('business_deals_given');
    final refGiv = getCount('referrals_given');
    final refRec = getCount('referrals_received');
    final test = getCount('testimonials_given');
    final vis = getCount('registered_visitors');
    final recPeers = getCount('recommended_peers');
    final reqs = getCount('listed_requirements');

    double parseAmount(dynamic val) {
      if (val is num) return val.toDouble();
      if (val == null) return 0.0;
      final clean = val
          .toString()
          .replaceAll(',', '')
          .replaceAll('₹', '')
          .replaceAll('Rs', '')
          .replaceAll('rs', '')
          .trim();
      return double.tryParse(clean) ?? 0.0;
    }

    double getAmount(String key) {
      final act = activities[key];
      if (act is Map<String, dynamic>) {
        final a =
            act['total_amount'] ??
            act['amount'] ??
            act['total_value'] ??
            act['value'] ??
            act['total_deal_amount'] ??
            act['deal_amount'];
        if (a != null) return parseAmount(a);
      }
      return parseAmount(
        json['${key}_amount'] ??
            json['${key}_value'] ??
            json['total_${key}_amount'],
      );
    }

    final dealsGivAmount = getAmount('business_deals_given');
    final dealsRecAmount = getAmount('business_deals_received');

    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    final rawBizDone =
        summary['total_business_done_with_peers_last_30_days'] ??
        summary['total_business_done'] ??
        summary['business_done'] ??
        summary['total_amount'] ??
        period['total_business_done_with_peers_last_30_days'] ??
        period['total_business_done'] ??
        period['business_done'] ??
        json['total_business_done_with_peers_last_30_days'] ??
        json['total_business_done'] ??
        json['business_done'];

    final bizDone = parseAmount(rawBizDone) > 0
        ? parseAmount(rawBizDone)
        : (dealsGivAmount + dealsRecAmount);

    final sDate = period['start_date']?.toString() ?? '';
    final eDate = period['end_date']?.toString() ?? '';
    final days = (period['total_days'] ?? 30) as int;
    final pName = (sDate.isNotEmpty && eDate.isNotEmpty)
        ? '$sDate to $eDate'
        : 'Last $days Days';

    final statement =
        json['gratitude_statement']?.toString() ??
        'In the last $days days, I completed $p2p P2P meeting(s), gave $dealsGiv business deal(s), received $dealsRec deal(s), and exchanged $refGiv referral(s).';

    final rawChecklist =
        json['checklist'] ?? json['items'] ?? json['activity_bullets'];
    final List<String> parsedChecklist = [];
    if (rawChecklist is List) {
      for (final item in rawChecklist) {
        if (item != null && item.toString().trim().isNotEmpty) {
          parsedChecklist.add(item.toString().trim());
        }
      }
    }

    final p2pText = getDisplayText('p2p_meetings');
    final dealsRecText = getDisplayText('business_deals_received');
    final dealsGivText = getDisplayText('business_deals_given');
    final refGivText = getDisplayText('referrals_given');
    final testText = getDisplayText('testimonials_given');

    final authorName =
        user['display_name']?.toString() ?? user['name']?.toString() ?? '';

    List<PeerActivityItem> parseActivityPeers(
      String key,
      String displayText,
      double totalAmount,
    ) {
      final act = activities[key];
      if (act is Map<String, dynamic>) {
        final rawItems = act['items'] ?? act['peers'] ?? act['related_items'];
        if (rawItems is List && rawItems.isNotEmpty) {
          final Map<String, PeerActivityItem> aggregated = {};
          for (final item in rawItems) {
            if (item is Map<String, dynamic>) {
              final name =
                  item['name']?.toString() ??
                  item['peer_name']?.toString() ??
                  item['display_name']?.toString() ??
                  '';
              final cleanName = name
                  .trim()
                  .replaceFirst(RegExp(r'^[•\-\*]\s*'), '')
                  .replaceAll(
                    RegExp(
                      r'^(with\s+|to\s+|from\s+|and\s+)',
                      caseSensitive: false,
                    ),
                    '',
                  )
                  .replaceAll(RegExp(r'[,;•\n\r]+$'), '')
                  .trim();
              if (cleanName.isEmpty) continue;
              if (GratitudeScriptFilterHelper.isPlaceholderItem(cleanName)) {
                continue;
              }

              final pId =
                  item['peer_id']?.toString() ??
                  item['user_id']?.toString() ??
                  item['member_id']?.toString() ??
                  '';
              final photo =
                  item['profile_photo_url']?.toString() ??
                  item['photo_url']?.toString() ??
                  item['avatar']?.toString() ??
                  '';
              final comp =
                  item['company']?.toString() ??
                  item['company_name']?.toString() ??
                  item['business_name']?.toString() ??
                  '';
              final desig =
                  item['designation']?.toString() ??
                  item['role']?.toString() ??
                  '';
              final pCity = item['city'] is Map
                  ? (item['city']['name']?.toString() ?? '')
                  : (item['city']?.toString() ??
                        item['business_city']?.toString() ??
                        item['location']?.toString() ??
                        '');
              final pCat =
                  item['category']?.toString() ??
                  item['business_category']?.toString() ??
                  item['category_name']?.toString() ??
                  '';
              final count = (item['count'] is num)
                  ? (item['count'] as num).toInt()
                  : int.tryParse(item['count']?.toString() ?? '') ?? 1;
              final amount = parseAmount(
                item['amount'] ?? item['deal_amount'] ?? item['value'],
              );

              final normKey =
                  cleanName.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

              if (aggregated.containsKey(normKey)) {
                final prev = aggregated[normKey]!;
                aggregated[normKey] = prev.copyWith(
                  count: prev.count + count,
                  amount: prev.amount + amount,
                  peerId: prev.peerId.isNotEmpty ? prev.peerId : pId,
                  photoUrl: prev.photoUrl.isNotEmpty ? prev.photoUrl : photo,
                  company: prev.company.isNotEmpty ? prev.company : comp,
                  designation: prev.designation.isNotEmpty
                      ? prev.designation
                      : desig,
                  city: prev.city.isNotEmpty ? prev.city : pCity,
                  category: prev.category.isNotEmpty ? prev.category : pCat,
                );
              } else {
                aggregated[normKey] = PeerActivityItem(
                  peerId: pId,
                  peerName: cleanName,
                  photoUrl: photo,
                  company: comp,
                  designation: desig,
                  city: pCity,
                  category: pCat,
                  count: count,
                  amount: amount,
                );
              }
            }
          }
          if (aggregated.isNotEmpty) return aggregated.values.toList();
        }
      }
      return LastMonthActivityEntity.extractPeerFrequencies(
        displayText,
        authorName: authorName,
        totalAmount: totalAmount,
      );
    }

    final parsedActivityPeers = <String, List<PeerActivityItem>>{
      'p2p_meetings': parseActivityPeers('p2p_meetings', p2pText, 0.0),
      'business_deals_received': parseActivityPeers(
        'business_deals_received',
        dealsRecText,
        dealsRecAmount,
      ),
      'business_deals_given': parseActivityPeers(
        'business_deals_given',
        dealsGivText,
        dealsGivAmount,
      ),
      'referrals_given': parseActivityPeers('referrals_given', refGivText, 0.0),
      'testimonials_given': parseActivityPeers(
        'testimonials_given',
        testText,
        0.0,
      ),
    };

    return LastMonthActivityModel(
      userName:
          user['display_name']?.toString() ??
          user['name']?.toString() ??
          'Peer',
      businessName:
          user['business_name']?.toString() ??
          user['company_name']?.toString() ??
          '',
      category:
          user['category']?.toString() ??
          user['business_category']?.toString() ??
          user['business_type']?.toString() ??
          '',
      designation:
          user['designation']?.toString() ??
          user['role']?.toString() ??
          user['title']?.toString() ??
          '',
      city: user['city'] is Map
          ? (user['city']['name']?.toString() ?? '')
          : (user['city']?.toString() ??
                user['business_city']?.toString() ??
                user['location']?.toString() ??
                ''),
      profilePhotoUrl: user['profile_photo_url']?.toString() ?? '',
      startDate: sDate,
      endDate: eDate,
      totalDays: days,
      p2pMeetings: p2p,
      dealsGiven: dealsGiv,
      dealsReceived: dealsRec,
      referralsGiven: refGiv,
      referralsReceived: refRec,
      testimonials: test,
      visitors: vis,
      recommendedPeers: recPeers,
      listedRequirements: reqs,
      p2pDisplayText: p2pText,
      dealsReceivedDisplayText: dealsRecText,
      dealsGivenDisplayText: dealsGivText,
      referralsGivenDisplayText: refGivText,
      testimonialsDisplayText: testText,
      periodName: pName,
      gratitudeStatement: statement,
      checklist: parsedChecklist,
      dealsGivenAmount: dealsGivAmount,
      dealsReceivedAmount: dealsRecAmount,
      totalBusinessDone: bizDone,
      activityPeers: parsedActivityPeers,
    );
  }

  LastMonthActivityEntity toEntity() {
    return LastMonthActivityEntity(
      userName: userName,
      businessName: businessName,
      category: category ?? '',
      designation: designation ?? '',
      city: city ?? '',
      profilePhotoUrl: profilePhotoUrl,
      startDate: startDate,
      endDate: endDate,
      totalDays: totalDays,
      p2pMeetings: p2pMeetings,
      dealsGiven: dealsGiven,
      dealsReceived: dealsReceived,
      referralsGiven: referralsGiven,
      referralsReceived: referralsReceived,
      testimonials: testimonials,
      visitors: visitors,
      recommendedPeers: recommendedPeers,
      listedRequirements: listedRequirements,
      p2pDisplayText: p2pDisplayText,
      dealsReceivedDisplayText: dealsReceivedDisplayText,
      dealsGivenDisplayText: dealsGivenDisplayText,
      referralsGivenDisplayText: referralsGivenDisplayText,
      testimonialsDisplayText: testimonialsDisplayText,
      periodName: periodName,
      gratitudeStatement: gratitudeStatement,
      checklist: checklist ?? const [],
      dealsGivenAmount: dealsGivenAmount,
      dealsReceivedAmount: dealsReceivedAmount,
      totalBusinessDone: totalBusinessDone,
      activityPeers: activityPeers ?? const {},
    );
  }
}
