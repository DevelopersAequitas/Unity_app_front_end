import 'dart:typed_data';
import 'dart:math';
import 'dart:io';

import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sync_pdf;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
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

    // Filter out leaders from peers (by ID, UserID, and Name)
    final leaderIds = <String>{};
    for (final l in circle.allLeaders) {
      if (l.userId != null && l.userId!.isNotEmpty) {
        leaderIds.add(l.userId!.toLowerCase());
      }
      if (l.id.isNotEmpty) {
        leaderIds.add(l.id.toLowerCase());
      }
    }

    final filteredPeers = peers.where((p) {
      final pUserId = p.userId?.toLowerCase() ?? '';
      final pId = p.id.toLowerCase();
      final pName = p.effectiveName.toLowerCase().trim();

      final isIdMatch =
          (pUserId.isNotEmpty && leaderIds.contains(pUserId)) ||
          leaderIds.contains(pId);
      final isNameMatch = circle.allLeaders.any(
        (l) => l.effectiveName.toLowerCase().trim() == pName,
      );

      return !isIdMatch && !isNameMatch;
    }).toList();

    // Prepare lists for Leaders
    final cl = circle.circleLeaders;
    final rl = circle.regionalLeaders;

    // Build data objects
    final allCardData = <_PdfCardData>[];

    final clData = cl
        .map(
          (l) => _PdfCardData(
            name: l.effectiveName,
            circleRole: (l.roleName != null && l.roleName!.isNotEmpty)
                ? l.roleName!
                : l.role,
            designation: l.designation,
            company: l.companyName,
            city: l.city,
            category: l.level4Category,
            isVerified: l.isVerified,
            isPro: l.isPro,
            avatarUrl: l.avatarUrl,
          ),
        )
        .toList();
    allCardData.addAll(clData);

    final rlData = rl
        .map(
          (l) => _PdfCardData(
            name: l.effectiveName,
            circleRole: (l.roleName != null && l.roleName!.isNotEmpty)
                ? l.roleName!
                : l.role,
            designation: l.designation,
            company: l.companyName,
            city: l.city,
            category: l.level4Category,
            isVerified: l.isVerified,
            isPro: l.isPro,
            avatarUrl: l.avatarUrl,
          ),
        )
        .toList();
    allCardData.addAll(rlData);

    final peerCardDataList = filteredPeers
        .map(
          (p) => _PdfCardData(
            name: p.effectiveName,
            circleRole: p.effectiveRoleLabel,
            designation: p.designation,
            company: p.companyName,
            city: p.city,
            category: p.effectiveCategoryTag,
            isVerified: p.isLeader,
            isPro: p.isPro,
            avatarUrl: p.avatarUrl,
          ),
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
                  bottom: pw.BorderSide(color: PdfColors.grey300, width: 1.5),
                ),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PEERS GLOBAL DIRECTORY',
                    style: pw.TextStyle(
                      fontSize: 11,
                      color: PdfColor.fromHex('#64748B'),
                      letterSpacing: 1.2,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    circle.name.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 26,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F172A'),
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    children: [
                      pw.Text(
                        circle.formattedLocation,
                        style: pw.TextStyle(
                          fontSize: 13,
                          color: PdfColor.fromHex('#475569'),
                        ),
                      ),
                      if (circle.category != null) ...[
                        pw.Text(
                          ' | ',
                          style: pw.TextStyle(
                            fontSize: 13,
                            color: PdfColor.fromHex('#94A3B8'),
                          ),
                        ),
                        pw.Text(
                          circle.category!,
                          style: pw.TextStyle(
                            fontSize: 13,
                            color: PdfColor.fromHex('#475569'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // 2. Leaders
            if (clData.isNotEmpty && rlData.isNotEmpty) ...[
              // Both present: Side by side matching
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      'CIRCLE LEADERS',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#1E3A8A'),
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Text(
                      'REGIONAL LEADERS',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#1E3A8A'),
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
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
              // Only Circle Leaders
              pw.Text(
                'CIRCLE LEADERS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#1E3A8A'),
                ),
              ),
              pw.SizedBox(height: 12),
              ...buildGridRows(clData),
            ] else if (rlData.isNotEmpty) ...[
              // Only Regional Leaders
              pw.Text(
                'REGIONAL LEADERS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#1E3A8A'),
                ),
              ),
              pw.SizedBox(height: 12),
              ...buildGridRows(rlData),
            ],

            if (clData.isNotEmpty || rlData.isNotEmpty) pw.SizedBox(height: 12),

            // 3. Peers Rows
            if (peerCardDataList.isNotEmpty) ...[
              pw.Text(
                'ALL PEERS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#1E3A8A'),
                ),
              ),
              pw.SizedBox(height: 12),
              ...buildGridRows(peerCardDataList),
            ],

            // Footer Info
            pw.SizedBox(height: 20),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F8FAFC'),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0')),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Total Peers:',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#334155'),
                    ),
                  ),
                  pw.Text(
                    '${filteredPeers.length}',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#1E3A8A'),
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

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0'), width: 1),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Avatar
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
                          fontSize: 12,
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
                    maxLines: 1,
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
  }
}
