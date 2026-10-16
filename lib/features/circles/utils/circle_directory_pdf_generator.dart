import 'dart:typed_data';
import 'dart:math';
import 'dart:io';

import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sync_pdf;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:unity_app/features/circles/domain/entities/circle_leader_entity.dart';
import '../../../../core/constants/app_environment.dart';
import '../domain/entities/circle_entity.dart';
import '../domain/entities/circle_member_entity.dart';

class _PdfCardData {
  final String name;
  final String circleRole;
  final String? designation;
  final String? company;
  final String? city;
  final String? category;
  final bool isVerified;
  final bool isPro;
  final String? avatarUrl;
  Uint8List? avatarBytes;
  final String? deepLinkUrl;
  final int p2pMeetings;
  final int businessDeals;
  final int testimonials;
  final int referrals;
  final int collaborations;
  final int getHelp;
  final int badges;
  final int lifeImpacted;

  _PdfCardData({
    required this.name,
    required this.circleRole,
    this.designation,
    this.company,
    this.city,
    this.category,
    this.isVerified = false,
    this.isPro = false,
    this.avatarUrl,
    this.deepLinkUrl,
    this.p2pMeetings = 0,
    this.businessDeals = 0,
    this.testimonials = 0,
    this.referrals = 0,
    this.collaborations = 0,
    this.getHelp = 0,
    this.badges = 0,
    this.lifeImpacted = 0,
  });
}

class CircleDirectoryPdfGenerator {
  static Future<Uint8List?> _downloadImage(String url) async {
    try {
      final request = await HttpClient().getUrl(Uri.parse(url));
      final response = await request.close();
      if (response.statusCode == 200) {
        final builder = BytesBuilder();
        await response.forEach((chunk) {
          builder.add(chunk);
        });
        return builder.toBytes();
      }
    } catch (_) {}
    return null;
  }

  static PdfColor _getGradientColor(double fraction) {
    // Blue: #1D4ED8 -> R: 29, G: 78, B: 216
    // Red:  #E11D48 -> R: 225, G: 29, B: 72
    final r = 29 + (225 - 29) * fraction;
    final g = 78 + (29 - 78) * fraction;
    final b = 216 + (72 - 216) * fraction;
    return PdfColor.fromInt(
      (0xFF << 24) | (r.toInt() << 16) | (g.toInt() << 8) | b.toInt(),
    );
  }

  static pw.Widget _buildGradientText(String text, pw.TextStyle style) {
    final spans = <pw.TextSpan>[];
    for (int i = 0; i < text.length; i++) {
      final fraction = text.length > 1 ? i / (text.length - 1) : 0.0;
      spans.add(
        pw.TextSpan(
          text: text[i],
          style: style.copyWith(color: _getGradientColor(fraction)),
        ),
      );
    }
    return pw.RichText(text: pw.TextSpan(children: spans), maxLines: 1);
  }

  static String _formatLeaderRole(String? rawRole, String? designation) {
    final r = (rawRole != null && rawRole.trim().isNotEmpty)
        ? rawRole.trim()
        : (designation ?? '');
    final lower = r.toLowerCase().replaceAll('_', ' ');
    if (lower == 'ded' || lower == 'district executive director') {
      return 'District Executive Director (DED)';
    }
    if (lower == 'eed' || lower == 'executive extension director') {
      return 'Executive Extension Director (EED)';
    }
    if (lower == 'id' || lower == 'industry director') {
      return 'Industry Director (ID)';
    }
    if (lower == 'founder') {
      return 'Circle Founder';
    }
    if (lower == 'director') {
      return 'Circle Director';
    }
    if (lower.contains('business growth')) {
      return 'Chair - Business Growth Committee';
    }
    if (lower.contains('membership growth')) {
      return 'Chair - Membership Growth Committee';
    }
    if (lower.contains('events') && lower.contains('impact')) {
      return 'Chair - Events & Impacts Committee';
    }
    if (lower == 'chair') {
      return 'Circle Chair';
    }
    return r;
  }

  static Future<Uint8List> generateDirectoryPdfBytes(
    CircleEntity circle,
    List<CircleMemberEntity> peers,
  ) async {
    final fallbackFonts = <pw.Font>[];
    try {
      fallbackFonts.add(await PdfGoogleFonts.notoSansGujaratiRegular());
    } catch (_) {}
    try {
      fallbackFonts.add(await PdfGoogleFonts.notoSansDevanagariRegular());
    } catch (_) {}
    try {
      fallbackFonts.add(await PdfGoogleFonts.notoColorEmoji());
    } catch (_) {}

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
        fontFallback: fallbackFonts,
      ),
    );

    // Load background image
    pw.MemoryImage? bgImage;
    try {
      final ByteData bgData = await rootBundle.load(
        'assets/images/icon-bg.png',
      );
      bgImage = pw.MemoryImage(bgData.buffer.asUint8List());
    } catch (_) {}

    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      buildBackground: (pw.Context context) {
        if (bgImage != null) {
          return pw.FullPage(
            ignoreMargins: true,
            child: pw.Center(
              child: pw.Opacity(
                opacity: 0.15,
                child: pw.Image(bgImage, fit: pw.BoxFit.contain, width: 400),
              ),
            ),
          );
        }
        return pw.Container();
      },
    );

    // Build complete list of all peers in this circle (including leaders without duplicates)
    final seenPeerKeys = <String>{};
    final allCirclePeers = <CircleMemberEntity>[];

    for (final p in peers) {
      final key = (p.userId != null && p.userId!.isNotEmpty)
          ? p.userId!.toLowerCase()
          : p.id.toLowerCase();
      final nameKey = p.effectiveName.toLowerCase().trim();
      seenPeerKeys.add(key);
      seenPeerKeys.add(nameKey);
      allCirclePeers.add(p);
    }

    for (final l in circle.allLeaders) {
      final key = (l.userId != null && l.userId!.isNotEmpty)
          ? l.userId!.toLowerCase()
          : l.id.toLowerCase();
      final nameKey = l.effectiveName.toLowerCase().trim();

      if (!seenPeerKeys.contains(key) && !seenPeerKeys.contains(nameKey)) {
        seenPeerKeys.add(key);
        seenPeerKeys.add(nameKey);
        allCirclePeers.add(
          CircleMemberEntity(
            id: l.id,
            userId: l.userId,
            name: l.effectiveName,
            companyName: l.companyName,
            designation: l.designation,
            avatarUrl: l.avatarUrl,
            city: l.city,
            level4Category: l.level4Category,
            role: l.role,
            isLeader: true,
            isPro: l.isPro,
          ),
        );
      }
    }

    // Prepare lists for Leaders (Filter out Global Admin, Super Admin, Admin, and EED from Regional Leaders)
    bool isExcludedRegionalLeader(CircleLeaderEntity leader) {
      final role = (leader.roleName ?? leader.role).trim().toLowerCase();
      final desig = (leader.designation ?? '').trim().toLowerCase();
      final checkStrings = [role, desig];
      for (final s in checkStrings) {
        if (s.contains('global admin') ||
            s.contains('global_admin') ||
            s.contains('super admin') ||
            s.contains('super_admin') ||
            s == 'admin' ||
            s.contains('admin') ||
            s == 'eed' ||
            s.contains('executive extension director')) {
          return true;
        }
      }
      return false;
    }

    final cl = circle.circleLeaders;
    final rl = circle.regionalLeaders.where((l) => !isExcludedRegionalLeader(l)).toList();

    // Build data objects
    final allCardData = <_PdfCardData>[];

    final clData = cl
        .map(
          (l) {
            final leaderPeerId =
                (l.userId != null && l.userId!.trim().isNotEmpty)
                    ? l.userId!.trim()
                    : l.id.trim();
            final deepLink = leaderPeerId.isNotEmpty
                ? AppEnvironment.getPeerProfileDeepLink(leaderPeerId)
                : null;
            return _PdfCardData(
              name: l.effectiveName,
              circleRole: _formatLeaderRole(
                (l.roleName != null && l.roleName!.isNotEmpty)
                    ? l.roleName!
                    : l.role,
                l.designation,
              ),
              designation: l.designation,
              company: l.companyName,
              city: l.city,
              category: l.level4Category,
              isVerified: l.isVerified,
              isPro: l.isPro,
              avatarUrl: l.avatarUrl,
              deepLinkUrl: deepLink,
            );
          },
        )
        .toList();
    allCardData.addAll(clData);

    final rlData = rl
        .map(
          (l) {
            final leaderPeerId =
                (l.userId != null && l.userId!.trim().isNotEmpty)
                    ? l.userId!.trim()
                    : l.id.trim();
            final deepLink = leaderPeerId.isNotEmpty
                ? AppEnvironment.getPeerProfileDeepLink(leaderPeerId)
                : null;
            return _PdfCardData(
              name: l.effectiveName,
              circleRole: _formatLeaderRole(
                (l.roleName != null && l.roleName!.isNotEmpty)
                    ? l.roleName!
                    : l.role,
                l.designation,
              ),
              designation: l.designation,
              company: l.companyName,
              city: l.city,
              category: l.level4Category,
              isVerified: l.isVerified,
              isPro: l.isPro,
              avatarUrl: l.avatarUrl,
              deepLinkUrl: deepLink,
            );
          },
        )
        .toList();
    allCardData.addAll(rlData);

    final peerCardDataList = allCirclePeers
        .map(
          (p) {
            final peerId = (p.userId != null && p.userId!.trim().isNotEmpty)
                ? p.userId!.trim()
                : p.id.trim();
            final deepLink = peerId.isNotEmpty
                ? AppEnvironment.getPeerProfileDeepLink(peerId)
                : null;
            return _PdfCardData(
              name: p.effectiveName,
              circleRole: p.effectiveRoleLabel,
              designation: p.designation,
              company: p.companyName,
              city: p.city,
              category: p.effectiveCategoryTag,
              isVerified: p.isLeader,
              isPro: p.isPro,
              avatarUrl: p.avatarUrl,
              deepLinkUrl: deepLink,
              p2pMeetings: p.p2pMeetingsCount,
              businessDeals: max(p.businessDealsGiven, p.businessDealsCount),
              testimonials: max(p.testimonialsGiven, p.testimonialsCount),
              referrals: max(p.referralsGiven, p.referralsCount),
              collaborations: p.collaborationsCount,
              getHelp: p.getHelpCount,
              badges: p.badgesCount,
              lifeImpacted: p.lifeImpactedCount ?? 0,
            );
          },
        )
        .toList();
    allCardData.addAll(peerCardDataList);

    // Download avatars concurrently in chunks of 10
    for (int i = 0; i < allCardData.length; i += 10) {
      final chunk = allCardData.skip(i).take(10);
      await Future.wait(
        chunk.map((data) async {
          if (data.avatarUrl != null && data.avatarUrl!.isNotEmpty) {
            data.avatarBytes = await _downloadImage(data.avatarUrl!);
          }
        }),
      );
    }

    // Helper to generate a 2-column grid row list for any list of card data
    List<pw.Widget> buildGridRows(List<_PdfCardData> items) {
      final List<pw.Widget> rows = [];
      for (int i = 0; i < items.length; i += 2) {
        final item1 = items[i];
        final item2 = (i + 1 < items.length) ? items[i + 1] : null;
        rows.add(
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _buildPeerCard(item1)),
              pw.SizedBox(width: 12),
              if (item2 != null)
                pw.Expanded(child: _buildPeerCard(item2))
              else
                pw.Expanded(child: pw.Container()),
            ],
          ),
        );
        rows.add(pw.SizedBox(height: 12));
      }
      return rows;
    }

    // --- AGGREGATE TOTAL ACTIVITY COUNTS FOR ALL PEERS & LEADERS ---
    int aggregateSum(
      dynamic circleVal,
      num? Function(CircleMemberEntity) peerVal,
    ) {
      int circleCount = 0;
      if (circleVal is num) {
        circleCount = circleVal.toInt();
      } else if (circleVal is String) {
        circleCount = int.tryParse(circleVal) ?? 0;
      }

      int membersSum = 0;
      for (final p in allCirclePeers) {
        try {
          final v = peerVal(p);
          if (v != null) {
            membersSum += v.toInt();
          }
        } catch (_) {}
      }
      return max(circleCount, membersSum);
    }

    final totalP2pMeetings = aggregateSum(
      circle.p2pMeetingsCount,
      (p) => p.p2pMeetingsCount,
    );
    final totalBusinessDeals = aggregateSum(
      circle.businessDealsGiven,
      (p) => max(p.businessDealsGiven, p.businessDealsCount),
    );
    final totalTestimonials = aggregateSum(
      circle.testimonialsGiven,
      (p) => max(p.testimonialsGiven, p.testimonialsCount),
    );
    final totalCollaborations = aggregateSum(
      circle.collaborationsCount,
      (p) => p.collaborationsCount,
    );
    final totalGetHelp = aggregateSum(
      circle.getHelpCount,
      (p) => p.getHelpCount,
    );
    final totalReferralsAsks = aggregateSum(
      circle.referralsAsksCount,
      (p) => p.referralsAsks,
    );
    final totalReferralsGiven = aggregateSum(
      circle.referralsGivenCount,
      (p) => max(p.referralsGiven, p.referralsCount),
    );
    final totalBadges = aggregateSum(
      circle.badgesCount,
      (p) => p.badgesCount,
    );
    final totalLifeImpacted = aggregateSum(
      circle.lifeImpactedCount,
      (p) => p.lifeImpactedCount,
    );
    final totalPeersCount = max(
      circle.membersCount,
      max(circle.peersCount, allCirclePeers.length),
    );
    final peerGridRows = buildGridRows(peerCardDataList);

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        build: (pw.Context context) {
          return [
            // 1. Header Section
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 16),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(
                    color: PdfColor.fromHex('#CBD5E1'),
                    width: 1.5,
                  ),
                ),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'PEERS GLOBAL COMMUNITY DIRECTORY',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColor.fromHex('#64748B'),
                          letterSpacing: 1.2,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (circle.stage != null && circle.stage!.isNotEmpty)
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#EFF6FF'),
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                            border: pw.Border.all(
                              color: PdfColor.fromHex('#BFDBFE'),
                            ),
                          ),
                          child: pw.Text(
                            circle.stage!,
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#1D4ED8'),
                            ),
                          ),
                        ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    circle.name.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F172A'),
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    children: [
                      if (circle.formattedLocation.isNotEmpty) ...[
                        pw.Text(
                          circle.formattedLocation,
                          style: pw.TextStyle(
                            fontSize: 12,
                            color: PdfColor.fromHex('#475569'),
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                      if (circle.category != null &&
                          circle.category!.isNotEmpty) ...[
                        if (circle.formattedLocation.isNotEmpty)
                          pw.Text(
                            '  |  ',
                            style: pw.TextStyle(
                              fontSize: 12,
                              color: PdfColor.fromHex('#94A3B8'),
                            ),
                          ),
                        pw.Text(
                          circle.category!,
                          style: pw.TextStyle(
                            fontSize: 12,
                            color: PdfColor.fromHex('#1D4ED8'),
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  // Metadata Badges (Rank, Meeting Frequency & Mode)
                  pw.Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (circle.rank != null && circle.rank!.isNotEmpty)
                        _buildMetaBadge(
                          'RANK',
                          circle.rank!,
                          PdfColor.fromHex('#FEF3C7'),
                          PdfColor.fromHex('#92400E'),
                        ),
                      _buildMetaBadge(
                        'FREQUENCY',
                        circle.meetingFrequency,
                        PdfColor.fromHex('#F1F5F9'),
                        PdfColor.fromHex('#334155'),
                      ),
                      _buildMetaBadge(
                        'MODE',
                        circle.meetingMode,
                        PdfColor.fromHex('#F1F5F9'),
                        PdfColor.fromHex('#334155'),
                      ),
                      _buildMetaBadge(
                        'TOTAL PEERS',
                        '$totalPeersCount Peers',
                        PdfColor.fromHex('#EFF6FF'),
                        PdfColor.fromHex('#1E3A8A'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),

            // About Circle Section
            if (circle.description != null &&
                circle.description!.trim().isNotEmpty) ...[
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#F8FAFC'),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                  border: pw.Border.all(
                    color: PdfColor.fromHex('#E2E8F0'),
                    width: 1,
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'ABOUT CIRCLE',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#1E3A8A'),
                        letterSpacing: 0.8,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      circle.description!.trim(),
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColor.fromHex('#334155'),
                        lineSpacing: 2.5,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),
            ],

            // Focus Areas / Sectors Tags
            if (circle.focusAreas.isNotEmpty) ...[
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FAFAFA'),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                  border: pw.Border.all(
                    color: PdfColor.fromHex('#E5E7EB'),
                    width: 1,
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'FOCUS AREAS & SECTORS',
                      style: pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#4B5563'),
                        letterSpacing: 0.6,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: circle.focusAreas.map((tag) {
                        return pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: pw.BoxDecoration(
                            color: PdfColors.white,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                            border: pw.Border.all(
                              color: PdfColor.fromHex('#CBD5E1'),
                              width: 0.75,
                            ),
                          ),
                          child: pw.Text(
                            tag,
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#1E293B'),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
            ],

            // 2. Leadership Section
            if (clData.isNotEmpty && rlData.isNotEmpty) ...[
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: _buildSectionHeader(
                      'CIRCLE LEADERS',
                      '(${clData.length})',
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: _buildSectionHeader(
                      'REGIONAL LEADERS',
                      '(${rlData.length})',
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              for (int i = 0; i < max(clData.length, rlData.length); i++) ...[
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: i < clData.length
                          ? _buildPeerCard(clData[i])
                          : pw.Container(),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: i < rlData.length
                          ? _buildPeerCard(rlData[i])
                          : pw.Container(),
                    ),
                  ],
                ),
                pw.SizedBox(height: 12),
              ],
            ] else if (clData.isNotEmpty) ...[
              _buildSectionHeader('CIRCLE LEADERS', '(${clData.length})'),
              pw.SizedBox(height: 10),
              ...buildGridRows(clData),
            ] else if (rlData.isNotEmpty) ...[
              _buildSectionHeader('REGIONAL LEADERS', '(${rlData.length})'),
              pw.SizedBox(height: 10),
              ...buildGridRows(rlData),
            ],

            if (clData.isNotEmpty || rlData.isNotEmpty) ...[
              pw.SizedBox(height: 12),
              pw.NewPage(),
            ],

            // 3. All Peers Directory
            if (peerCardDataList.isNotEmpty) ...[
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    'ALL PEERS',
                    '(${peerCardDataList.length} Peers)',
                  ),
                  pw.SizedBox(height: 10),
                  if (peerGridRows.isNotEmpty) peerGridRows.first,
                ],
              ),
              if (peerGridRows.length > 1) ...peerGridRows.sublist(1),
            ],

            pw.SizedBox(height: 18),

            // 4. Circle Activity & Community Impact Summary Section (After Peers)
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F8FAFC'),
                borderRadius: const pw.BorderRadius.all(
                  pw.Radius.circular(12),
                ),
                border: pw.Border.all(
                  color: PdfColor.fromHex('#CBD5E1'),
                  width: 1.2,
                ),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'CIRCLE ACTIVITY & COMMUNITY IMPACT',
                            style: pw.TextStyle(
                              fontSize: 13,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#1E3A8A'),
                              letterSpacing: 0.8,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'Total combined contributions & collaboration activities of all peers in this circle:',
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              color: PdfColor.fromHex('#64748B'),
                            ),
                          ),
                        ],
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: pw.BoxDecoration(
                          gradient: const pw.LinearGradient(
                            colors: [
                              PdfColor(0.114, 0.306, 0.847),
                              PdfColor(0.882, 0.114, 0.282),
                            ],
                          ),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(6),
                          ),
                        ),
                        child: pw.Text(
                          'COMMUNITY STATS',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 14),

                  // 3-Column Metric Cards Grid
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: _buildMetricCard(
                          'P2P MEETINGS',
                          '$totalP2pMeetings',
                          '1-on-1 Peer Meetings',
                          PdfColor.fromHex('#EFF6FF'),
                          PdfColor.fromHex('#1D4ED8'),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: _buildMetricCard(
                          'BUSINESS DEALS',
                          '$totalBusinessDeals',
                          'Deals & Business Given',
                          PdfColor.fromHex('#ECFDF5'),
                          PdfColor.fromHex('#059669'),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: _buildMetricCard(
                          'TESTIMONIALS',
                          '$totalTestimonials',
                          'Testimonials Given',
                          PdfColor.fromHex('#FFFBEB'),
                          PdfColor.fromHex('#D97706'),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),

                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: _buildMetricCard(
                          'COLLABORATIONS',
                          '$totalCollaborations',
                          'Projects & Ventures',
                          PdfColor.fromHex('#FAF5FF'),
                          PdfColor.fromHex('#7E22CE'),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: _buildMetricCard(
                          'GET HELP / ASKS',
                          '$totalGetHelp',
                          'Help & Requirements',
                          PdfColor.fromHex('#FFF1F2'),
                          PdfColor.fromHex('#E11D48'),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: _buildMetricCard(
                          'REFERRAL ASKS',
                          '$totalReferralsAsks',
                          'Business Referral Asks',
                          PdfColor.fromHex('#F0FDF4'),
                          PdfColor.fromHex('#16A34A'),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),

                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: _buildMetricCard(
                          'REFERRALS GIVEN',
                          '$totalReferralsGiven',
                          'Referrals Connected',
                          PdfColor.fromHex('#EFF6FF'),
                          PdfColor.fromHex('#2563EB'),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: _buildMetricCard(
                          'BADGES EARNED',
                          '$totalBadges',
                          'Milestones & Badges',
                          PdfColor.fromHex('#FEF3C7'),
                          PdfColor.fromHex('#B45309'),
                        ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: _buildMetricCard(
                          'LIVES IMPACTED',
                          '$totalLifeImpacted',
                          'Peers & Communities',
                          PdfColor.fromHex('#F1F5F9'),
                          PdfColor.fromHex('#0F172A'),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),

                  // Bottom Summary Banner
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(6),
                      ),
                      border: pw.Border.all(
                        color: PdfColor.fromHex('#E2E8F0'),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total Active Peers: $totalPeersCount Peers',
                          style: pw.TextStyle(
                            fontSize: 10.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColor.fromHex('#334155'),
                          ),
                        ),
                        pw.Text(
                          'Peers Global Unity · Community of Collaboration',
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontStyle: pw.FontStyle.italic,
                            color: PdfColor.fromHex('#64748B'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    final dynamicBytes = await pdf.save();

    // Load the Canva template PDF
    final ByteData data = await rootBundle.load('assets/pdf/PGU.pdf');
    final Uint8List staticBytes = data.buffer.asUint8List();

    final sync_pdf.PdfDocument newDocument = sync_pdf.PdfDocument();
    final sync_pdf.PdfDocument dynamicPdf = sync_pdf.PdfDocument(
      inputBytes: dynamicBytes,
    );
    final sync_pdf.PdfDocument staticPdf = sync_pdf.PdfDocument(
      inputBytes: staticBytes,
    );

    // 1. Add dynamic pages
    for (int i = 0; i < dynamicPdf.pages.count; i++) {
      final sync_pdf.PdfPage page = dynamicPdf.pages[i];
      final sync_pdf.PdfSection section = newDocument.sections!.add();
      section.pageSettings.size = page.size;
      section.pageSettings.margins.all = 0;
      final sync_pdf.PdfPage newPage = section.pages.add();
      newPage.graphics.drawPdfTemplate(page.createTemplate(), ui.Offset.zero);
    }

    // 2. Add static pages from PGU.pdf
    for (int i = 0; i < staticPdf.pages.count; i++) {
      final sync_pdf.PdfPage page = staticPdf.pages[i];
      final sync_pdf.PdfSection section = newDocument.sections!.add();
      section.pageSettings.size = page.size;
      section.pageSettings.margins.all = 0;
      final sync_pdf.PdfPage newPage = section.pages.add();
      newPage.graphics.drawPdfTemplate(page.createTemplate(), ui.Offset.zero);
    }

    final List<int> mergedBytes = await newDocument.save();
    dynamicPdf.dispose();
    staticPdf.dispose();
    newDocument.dispose();

    return Uint8List.fromList(mergedBytes);
  }

  static pw.Widget _buildSectionHeader(String title, String countLabel) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#1E3A8A'),
            letterSpacing: 0.6,
          ),
        ),
        if (countLabel.isNotEmpty) ...[
          pw.SizedBox(width: 6),
          pw.Text(
            countLabel,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#64748B'),
            ),
          ),
        ],
      ],
    );
  }

  static pw.Widget _buildMetaBadge(
    String label,
    String value,
    PdfColor bgColor,
    PdfColor textColor,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
        border: pw.Border.all(
          color: textColor.isLight ? PdfColor.fromHex('#CBD5E1') : textColor,
          width: 0.6,
        ),
      ),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            '$label: ',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: textColor,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMetricCard(
    String label,
    String count,
    String subtitle,
    PdfColor bgColor,
    PdfColor accentColor,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(
          color: PdfColor.fromHex('#E2E8F0'),
          width: 1,
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            count,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: accentColor,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#1E293B'),
              letterSpacing: 0.3,
            ),
            maxLines: 1,
          ),
          pw.SizedBox(height: 1),
          pw.Text(
            subtitle,
            style: pw.TextStyle(
              fontSize: 7.5,
              color: PdfColor.fromHex('#64748B'),
            ),
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildAvatarInitial(String initial) {
    return pw.Container(
      width: 38,
      height: 38,
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#EFF6FF'),
        shape: pw.BoxShape.circle,
        border: pw.Border.all(color: PdfColor.fromHex('#DBEAFE'), width: 1),
      ),
      alignment: pw.Alignment.center,
      child: pw.Text(
        initial,
        style: pw.TextStyle(
          fontSize: 16,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromHex('#1E3A8A'),
        ),
      ),
    );
  }

  static pw.Widget _buildPeerCard(_PdfCardData data) {
    final initial = data.name.isNotEmpty ? data.name[0].toUpperCase() : 'P';

    pw.Widget avatarWidget;
    if (data.avatarBytes != null) {
      try {
        final img = pw.MemoryImage(data.avatarBytes!);
        avatarWidget = pw.Container(
          width: 38,
          height: 38,
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            image: pw.DecorationImage(image: img, fit: pw.BoxFit.cover),
            border: pw.Border.all(color: PdfColor.fromHex('#DBEAFE'), width: 1),
          ),
        );
      } catch (_) {
        avatarWidget = _buildAvatarInitial(initial);
      }
    } else {
      avatarWidget = _buildAvatarInitial(initial);
    }

    final designationCompanyParts = <String>[];
    if (data.designation != null && data.designation!.isNotEmpty) {
      designationCompanyParts.add(data.designation!);
    }
    if (data.company != null && data.company!.isNotEmpty) {
      designationCompanyParts.add(data.company!);
    }
    final designationCompany = designationCompanyParts.join(' · ');

    final cardContent = pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0'), width: 1),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Avatar (Clickable link)
          if (data.deepLinkUrl != null && data.deepLinkUrl!.isNotEmpty)
            pw.UrlLink(
              destination: data.deepLinkUrl!,
              child: avatarWidget,
            )
          else
            avatarWidget,
          pw.SizedBox(width: 10),
          // Details
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Circle Role (e.g. Chair Business Growth Committee) - ONLY IF LEADER
                if (data.circleRole.isNotEmpty &&
                    data.circleRole.toLowerCase() != 'member' &&
                    data.circleRole.toLowerCase() != 'peer' &&
                    data.circleRole.toLowerCase() != 'none') ...[
                  pw.Text(
                    data.circleRole,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#1D4ED8'),
                    ),
                    maxLines: 1,
                  ),
                  pw.SizedBox(height: 3),
                ],
                // Name & Badges
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Flexible(
                      child: pw.Text(
                        data.name.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 11.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#0F172A'),
                        ),
                        maxLines: 1,
                        overflow: pw.TextOverflow.clip,
                      ),
                    ),

                    if (data.isPro) ...[
                      pw.SizedBox(width: 4),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1.5,
                        ),
                        decoration: pw.BoxDecoration(
                          gradient: const pw.LinearGradient(
                            colors: [
                              PdfColor(0.114, 0.306, 0.847),
                              PdfColor(0.882, 0.114, 0.282),
                            ],
                            begin: pw.Alignment.centerLeft,
                            end: pw.Alignment.centerRight,
                          ),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                        child: pw.Text(
                          'PRO',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                pw.SizedBox(height: 3),
                // Location (No Emojis)
                if (data.city != null && data.city!.isNotEmpty) ...[
                  pw.Text(
                    data.city!,
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      color: PdfColor.fromHex('#64748B'),
                    ),
                    maxLines: 1,
                  ),
                  pw.SizedBox(height: 2),
                ],
                // Designation & Company (No Emojis)
                if (designationCompany.isNotEmpty) ...[
                  pw.Text(
                    designationCompany,
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      color: PdfColor.fromHex('#64748B'),
                    ),
                    maxLines: 2,
                  ),
                ],
                // Category Tag (Gradient Text)
                if (data.category != null && data.category!.isNotEmpty) ...[
                  pw.SizedBox(height: 3),
                  _buildGradientText(
                    data.category!,
                    pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (data.deepLinkUrl != null && data.deepLinkUrl!.isNotEmpty) {
      return pw.UrlLink(
        destination: data.deepLinkUrl!,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
