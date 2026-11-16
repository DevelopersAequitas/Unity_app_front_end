import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/timeline_mention_entity.dart';

/// A rich text widget that renders timeline post descriptions with:
/// 1. Mentioned peer names in UPPERCASE.
/// 2. Brand gradient styling for peer mentions.
/// 3. Clickable interaction to open the mentioned peer's profile.
/// 4. Reliable "Show more" / "Show less" toggle for long text with clean ellipsis truncation.
class MentionTextView extends StatefulWidget {
  final String text;
  final List<TimelineMentionEntity> mentions;
  final TextStyle? style;
  final int maxLines;
  final bool expandable;
  final String moreLabel;
  final String lessLabel;
  final void Function(String peerId)? onMentionTap;

  const MentionTextView({
    super.key,
    required this.text,
    this.mentions = const [],
    this.style,
    this.maxLines = 3,
    this.expandable = true,
    this.moreLabel = 'Show more',
    this.lessLabel = 'Show less',
    this.onMentionTap,
  });

  @override
  State<MentionTextView> createState() => _MentionTextViewState();
}

class _MentionTextViewState extends State<MentionTextView> {
  bool _isExpanded = false;

  @override
  void didUpdateWidget(covariant MentionTextView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) {
      _isExpanded = false;
    }
  }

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

    final fullRawSpans = _buildSpans(rawText, defaultStyle);
    final fullRawTextSpan = TextSpan(children: fullRawSpans, style: defaultStyle);

    if (!widget.expandable) {
      return Text.rich(fullRawTextSpan);
    }

    // Collapse multiple consecutive blank lines when collapsed so preview lines aren't just empty space
    final displaySource = (!_isExpanded)
        ? rawText.replaceAll(RegExp(r'\n\s*\n+'), '\n')
        : rawText;

    final previewSpans = _buildSpans(displaySource, defaultStyle);
    final previewTextSpan = TextSpan(children: previewSpans, style: defaultStyle);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : (MediaQuery.maybeOf(context)?.size.width ?? 360) - 28;

        // Measure with original rawText layout
        final tpRaw = TextPainter(
          text: fullRawTextSpan,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: widget.maxLines,
        )..layout(maxWidth: maxWidth);

        // Also measure preview layout
        final tpPreview = TextPainter(
          text: previewTextSpan,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: widget.maxLines,
        )..layout(maxWidth: maxWidth);

        final bool exceedsLines = tpRaw.didExceedMaxLines ||
            tpPreview.didExceedMaxLines ||
            rawText.split(RegExp(r'\r?\n')).length > widget.maxLines ||
            (rawText != displaySource);

        tpRaw.dispose();
        tpPreview.dispose();

        if (!exceedsLines) {
          return Text.rich(fullRawTextSpan);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: !_isExpanded
                  ? () => setState(() => _isExpanded = true)
                  : null,
              behavior: HitTestBehavior.translucent,
              child: Text.rich(
                _isExpanded ? fullRawTextSpan : previewTextSpan,
                maxLines: _isExpanded ? null : widget.maxLines,
                overflow:
                    _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isExpanded ? widget.lessLabel : widget.moreLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColor.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 14,
                      color: AppColor.primaryBlue,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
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
