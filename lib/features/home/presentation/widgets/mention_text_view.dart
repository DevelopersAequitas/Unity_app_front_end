import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/timeline_mention_entity.dart';

/// A rich text widget that renders timeline post descriptions with:
/// 1. Mentioned peer names in UPPERCASE.
/// 2. Brand gradient styling for peer mentions.
/// 3. Clickable interaction to open the mentioned peer's profile.
/// 4. Inline "...." truncation at the end of maxLines (even across newlines) with tap-to-expand.
class MentionTextView extends StatefulWidget {
  final String text;
  final List<TimelineMentionEntity> mentions;
  final TextStyle? style;
  final int maxLines;
  final bool expandable;
  final void Function(String peerId)? onMentionTap;

  const MentionTextView({
    super.key,
    required this.text,
    this.mentions = const [],
    this.style,
    this.maxLines = 3,
    this.expandable = true,
    this.onMentionTap,
  });

  @override
  State<MentionTextView> createState() => _MentionTextViewState();
}

class _MentionTextViewState extends State<MentionTextView> {
  bool _isExpanded = false;

  void _handlePeerTap(String peerId) {
    if (peerId.trim().isEmpty) return;
    if (widget.onMentionTap != null) {
      widget.onMentionTap!(peerId);
    } else {
      Navigator.pushNamed(context, AppRoutes.peerProfile, arguments: peerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawText = widget.text.trim();
    if (rawText.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultStyle =
        widget.style ??
        TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w400,
          height: 1.45,
          color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
        );

    // Collapse multiple consecutive blank lines when collapsed so preview lines aren't empty
    final displaySource = (!_isExpanded && widget.expandable)
        ? rawText.replaceAll(RegExp(r'\n\s*\n+'), '\n')
        : rawText;

    final fullSpans = _buildSpans(displaySource, defaultStyle);
    final fullTextSpan = TextSpan(children: fullSpans, style: defaultStyle);

    if (!widget.expandable) {
      return Text.rich(fullTextSpan);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final tp = TextPainter(
          text: fullTextSpan,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);

        final lineMetrics = tp.computeLineMetrics();
        final exceedsMaxLines = lineMetrics.length > widget.maxLines;

        if (!exceedsMaxLines || _isExpanded) {
          return GestureDetector(
            onTap: exceedsMaxLines
                ? () => setState(() => _isExpanded = false)
                : null,
            behavior: HitTestBehavior.translucent,
            child: Text.rich(
              TextSpan(
                children: _buildSpans(rawText, defaultStyle),
                style: defaultStyle,
              ),
            ),
          );
        }

        final lastLine = lineMetrics[widget.maxLines - 1];
        final targetY = lastLine.baseline - (lastLine.ascent * 0.25);
        final targetX = (constraints.maxWidth - 28).clamp(
          0.0,
          constraints.maxWidth,
        );
        final endPos = tp.getPositionForOffset(Offset(targetX, targetY));

        final truncatedSpans = _truncateSpans(
          fullSpans,
          endPos.offset,
          defaultStyle,
        );

        return GestureDetector(
          onTap: () => setState(() => _isExpanded = true),
          behavior: HitTestBehavior.translucent,
          child: Text.rich(
            TextSpan(children: truncatedSpans, style: defaultStyle),
            maxLines: widget.maxLines,
            overflow: TextOverflow.clip,
          ),
        );
      },
    );
  }

  List<InlineSpan> _truncateSpans(
    List<InlineSpan> spans,
    int maxOffset,
    TextStyle baseStyle,
  ) {
    final result = <InlineSpan>[];
    int remaining = maxOffset;

    for (final span in spans) {
      if (remaining <= 0) break;
      if (span is TextSpan) {
        final spanText = span.text ?? '';
        if (spanText.length <= remaining) {
          result.add(span);
          remaining -= spanText.length;
        } else {
          final cut = spanText.substring(0, remaining);
          if (cut.isNotEmpty) {
            result.add(
              TextSpan(
                text: cut,
                style: span.style,
                recognizer: span.recognizer,
              ),
            );
          }
          remaining = 0;
          break;
        }
      }
    }

    while (result.isNotEmpty && result.last is TextSpan) {
      final last = result.last as TextSpan;
      final trimmed = (last.text ?? '').replaceAll(RegExp(r'[\s\r\n]+$'), '');
      if (trimmed.isEmpty) {
        result.removeLast();
      } else {
        result[result.length - 1] = TextSpan(
          text: trimmed,
          style: last.style,
          recognizer: last.recognizer,
        );
        break;
      }
    }

    result.add(
      TextSpan(
        text: ' ....',
        style: baseStyle.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );

    return result;
  }

  List<InlineSpan> _buildSpans(String text, TextStyle baseStyle) {
    final List<InlineSpan> spans = [];

    // Sort mentions by name length descending so multi-word names take priority
    final sortedMentions = List<TimelineMentionEntity>.from(widget.mentions)
      ..sort((a, b) => b.name.length.compareTo(a.name.length));

    final List<String> knownMentionPatterns = [];
    for (final m in sortedMentions) {
      if (m.name.trim().isNotEmpty) {
        knownMentionPatterns.add('(?:@)?${RegExp.escape(m.name.trim())}');
      }
      if (m.username != null && m.username!.trim().isNotEmpty) {
        knownMentionPatterns.add('(?:@)?${RegExp.escape(m.username!.trim())}');
      }
    }

    final knownMentionsSubRegex = knownMentionPatterns.isNotEmpty
        ? '|(${knownMentionPatterns.join('|')})'
        : '';

    // Comprehensive regex that matches:
    // 1) Markdown mention: @[Display Name](peerId) or @[Display Name](id:123)
    // 2) Tagged mention: @{peerId:Display Name} or @[peerId:Display Name]
    // 3) Known mentions from payload: @Exact Full Name
    // 4) Plain mention fallback: @Word or @Word Word
    final pattern = RegExp(
      r'@\[([^\]]+)\]\(([^)]+)\)|@\{([^:]+):([^}]+)\}|@\[([^:]+):([^\]]+)\]' +
          knownMentionsSubRegex +
          r'|@([a-zA-Z0-9_\.\-]+(?:\s+[a-zA-Z0-9_\.\-]+)?)',
      multiLine: true,
    );

    int lastIndex = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(
            text: text.substring(lastIndex, match.start),
            style: baseStyle,
          ),
        );
      }

      String mentionName = '';
      String peerId = '';

      if (match.group(1) != null && match.group(2) != null) {
        // @[Display Name](peerId)
        mentionName = match.group(1)!;
        peerId = match.group(2)!.replaceAll('id:', '').trim();
      } else if (match.group(3) != null && match.group(4) != null) {
        // @{peerId:Display Name}
        peerId = match.group(3)!.trim();
        mentionName = match.group(4)!;
      } else if (match.group(5) != null && match.group(6) != null) {
        // @[peerId:Display Name]
        peerId = match.group(5)!.trim();
        mentionName = match.group(6)!;
      } else {
        // Known mention or plain mention
        final fullMatch = match.group(0) ?? '';
        final cleanName = fullMatch.startsWith('@')
            ? fullMatch.substring(1).trim()
            : fullMatch.trim();

        // Search in mentions list
        final matchedMention = widget.mentions
            .where(
              (m) =>
                  m.name.trim().toLowerCase() == cleanName.toLowerCase() ||
                  m.username?.trim().toLowerCase() == cleanName.toLowerCase(),
            )
            .firstOrNull;

        if (matchedMention != null) {
          peerId = matchedMention.id;
          mentionName = matchedMention.name;
        } else {
          mentionName = cleanName;
        }
      }

      if (mentionName.isNotEmpty) {
        // Display in UPPERCASE, no @ prefix
        final displayText = mentionName.toUpperCase();

        spans.add(
          TextSpan(
            text: displayText,
            style: baseStyle.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColor.primaryBlue,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => _handlePeerTap(peerId),
          ),
        );
      }

      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex), style: baseStyle));
    }

    return spans;
  }
}
