import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/ai_chat_attachment_entity.dart';

class AiChatFormattedText extends StatelessWidget {
  final String text;
  final Color textColor;
  final List<AiChatAttachmentEntity> attachments;
  final ValueChanged<AiChatAttachmentItemEntity>? onItemTap;

  const AiChatFormattedText({
    super.key,
    required this.text,
    required this.textColor,
    this.attachments = const [],
    this.onItemTap,
  });

  static String normalizePeerTerms(String input) {
    if (input.isEmpty) return input;
    return input
        .replaceAll(
          RegExp(
            r'^\s*[\*\-•\d\.]*\s*\**(?:Open|Launch|Log\s*in\s*to)\s+(?:the\s+)?(?:Peers\s+Global\s+)?(?:Unity\s+)?App\.?\**\s*\n?',
            caseSensitive: false,
            multiLine: true,
          ),
          '',
        )
        .replaceAll(
          RegExp(r'\b(?:within|inside|in|through)\s+the\s+\**(?:Peers\s+Global\s+)?Unity\s+app\**', caseSensitive: false),
          'right here',
        )
        .replaceAll(RegExp(r'\bPeers\s*&\s*Members\b', caseSensitive: false), 'Peers')
        .replaceAll(RegExp(r'\bPeer\s+Member\b', caseSensitive: false), 'Peer')
        .replaceAll(RegExp(r'\bPeers\s+Global\s+networking\b', caseSensitive: false), 'Peers Global')
        .replaceAll(RegExp(r'\bB2B\s+networking\b', caseSensitive: false), 'B2B collaboration')
        .replaceAllMapped(RegExp(r'\b[Nn]etworking\b'), (m) => m.group(0)![0] == 'N' ? 'Connections' : 'connections')
        .replaceAllMapped(RegExp(r'\b[Mm]embers\b'), (m) => m.group(0)![0] == 'M' ? 'Peers' : 'peers')
        .replaceAllMapped(RegExp(r'\b[Mm]ember\b'), (m) => m.group(0)![0] == 'M' ? 'Peer' : 'peer');
  }

  static String stripMarkdown(String input) {
    return normalizePeerTerms(input)
        .replaceAll(RegExp(r'^\s*[\*\-•]\s+', multiLine: true), '• ')
        .replaceAll(RegExp(r'^\s*#{1,6}\s*', multiLine: true), '')
        .replaceAll('**', '')
        .replaceAll('__', '')
        .replaceAll('`', '')
        .replaceAllMapped(RegExp(r'(?<!\w)\*([^\*\n]+)\*(?!\w)'), (m) => m.group(1)!)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final lines = normalizePeerTerms(text.trim()).split('\n');
    final baseStyle = AppTypography.bodyLarge.copyWith(color: textColor);
    final boldStyle = baseStyle.copyWith(fontWeight: FontWeight.w500);
    final List<InlineSpan> spans = [];

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].trimRight().replaceFirst(RegExp(r'^\s*#{1,6}\s*'), '');
      final bulletMatch = RegExp(r'^\s*[\*\-•]\s+(.*)$').firstMatch(line);
      if (bulletMatch != null) line = '• ${bulletMatch.group(1)!.trim()}';
      spans.addAll(_parseInlineSpans(line, baseStyle, boldStyle));
      if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }
    return RichText(text: TextSpan(style: baseStyle, children: spans));
  }

  List<InlineSpan> _parseInlineSpans(String line, TextStyle baseStyle, TextStyle boldStyle) {
    final List<InlineSpan> result = [];
    final regex = RegExp(r'\*\*(.+?)\*\*');
    int lastEnd = 0;
    for (final match in regex.allMatches(line)) {
      if (match.start > lastEnd) {
        result.add(TextSpan(text: _clean(line.substring(lastEnd, match.start)), style: baseStyle));
      }
      final boldContent = _clean(match.group(1) ?? '');
      final linkedItem = _resolveTappableItem(boldContent, line);
      if (linkedItem != null && onItemTap != null) {
        result.add(
          TextSpan(
            text: boldContent,
            style: boldStyle.copyWith(
              color: AppColor.primaryBlue,
              decoration: TextDecoration.underline,
              decorationColor: AppColor.primaryBlue,
            ),
            recognizer: TapGestureRecognizer()..onTap = () => onItemTap!(linkedItem),
          ),
        );
      } else {
        result.add(TextSpan(text: boldContent, style: boldStyle));
      }
      lastEnd = match.end;
    }
    if (lastEnd < line.length) {
      result.add(TextSpan(text: _clean(line.substring(lastEnd)), style: baseStyle));
    }
    return result;
  }

  AiChatAttachmentItemEntity? _resolveTappableItem(String boldText, String fullLine) {
    final target = boldText.trim().toLowerCase();
    if (target.isEmpty || target.endsWith(':')) return null;
    for (final group in attachments) {
      for (final item in group.items) {
        final t = item.title.trim().toLowerCase();
        if (t.isNotEmpty && (t == target || t.contains(target))) return item;
      }
    }
    if (fullLine.startsWith('• ') && !fullLine.contains('($boldText') && fullLine.contains('(')) {
      return AiChatAttachmentItemEntity(
        id: '',
        title: boldText.trim(),
        route: '/peers',
        routeParams: {'searchQuery': boldText.trim()},
      );
    }
    return null;
  }

  String _clean(String v) => v.replaceAll('**', '').replaceAll('`', '');
}
