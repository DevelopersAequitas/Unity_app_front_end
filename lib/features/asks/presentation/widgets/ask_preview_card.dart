import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import '../../domain/entities/ask_submission_entity.dart';

class AskPreviewCard extends StatelessWidget {
  final AskSubmissionEntity submission;

  const AskPreviewCard({super.key, required this.submission});

  String _expandFullForms(String text) {
    if (text.isEmpty) return '';
    String s = text.replaceAll('_', ' ');
    s = s.replaceAllMapped(RegExp(r'\b(sp|jv)\b', caseSensitive: false), (m) {
      final match = m.group(0)!.toLowerCase();
      if (match == 'sp') return 'Strategic Partner';
      if (match == 'jv') return 'Joint Venture';
      return m.group(0)!;
    });
    return s;
  }

  String _capitalizeWords(String s) {
    if (s.isEmpty) return '';
    return s
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) {
          final lower = w.toLowerCase();
          if (lower == 'strategic') return 'Strategic';
          if (lower == 'partner') return 'Partner';
          if (lower == 'joint') return 'Joint';
          if (lower == 'venture') return 'Venture';
          return '${w[0].toUpperCase()}${w.substring(1)}';
        })
        .join(' ');
  }

  String _formatOption(dynamic code) {
    if (code == null) return '';
    final codeStr = code.toString().trim();
    if (codeStr.isEmpty) return '';

    // If it already contains 'Strategic Partner', return as is
    if (codeStr.toLowerCase().contains('strategic partner')) {
      return codeStr;
    }

    // 1. Try finding human-readable label from formConfig if available
    String? cleanLabel;
    if (submission.formConfig != null) {
      for (final group in submission.formConfig!.groups) {
        for (final opt in group.options) {
          if (opt.code.toLowerCase() == codeStr.toLowerCase() &&
              opt.label.isNotEmpty) {
            cleanLabel = opt.label;
            break;
          }
        }
      }
    }

    final lowerCode = codeStr.toLowerCase();

    // If code represents Strategic Partner Bring:
    if (lowerCode.startsWith('sp_bring_') ||
        lowerCode.startsWith('sp_bring ') ||
        lowerCode.startsWith('sp bring')) {
      final remainder =
          cleanLabel ??
          codeStr.replaceAll(
            RegExp(
              r'^(sp_bring_|sp_bring\s*|sp\s*bring\s*)',
              caseSensitive: false,
            ),
            '',
          );
      final capitalized = _capitalizeWords(remainder);
      return 'Strategic Partner Bring $capitalized';
    }

    // If code represents Strategic Partner Need:
    if (lowerCode.startsWith('sp_need_') ||
        lowerCode.startsWith('sp_need ') ||
        lowerCode.startsWith('sp need')) {
      final remainder =
          cleanLabel ??
          codeStr.replaceAll(
            RegExp(
              r'^(sp_need_|sp_need\s*|sp\s*need\s*)',
              caseSensitive: false,
            ),
            '',
          );
      final capitalized = _capitalizeWords(remainder);
      return 'Strategic Partner Need $capitalized';
    }

    // If code starts with general sp_
    if (lowerCode.startsWith('sp_') || lowerCode.startsWith('sp ')) {
      final remainder =
          cleanLabel ??
          codeStr.replaceAll(RegExp(r'^(sp_|sp\s*)', caseSensitive: false), '');
      final capitalized = _capitalizeWords(remainder);
      return 'Strategic Partner $capitalized';
    }

    // If code represents Joint Venture
    if (lowerCode.startsWith('jv_') || lowerCode.startsWith('jv ')) {
      final remainder =
          cleanLabel ??
          codeStr.replaceAll(RegExp(r'^(jv_|jv\s*)', caseSensitive: false), '');
      final capitalized = _capitalizeWords(remainder);
      return 'Joint Venture $capitalized';
    }

    // Fallback: expand any internal 'sp' or 'jv'
    final baseText = cleanLabel ?? codeStr;
    return _capitalizeWords(_expandFullForms(baseText));
  }

  String _formatList(dynamic list) {
    if (list == null) return 'None selected';
    if (list is List) {
      if (list.isEmpty) return 'None selected';
      return list.map((e) => _formatOption(e)).join(', ');
    }
    return _formatOption(list);
  }

  String _capitalize(String? s) {
    if (s == null || s.isEmpty) return '';
    return _formatOption(s);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final bodyColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
    final isReferral = submission.flow.code.toLowerCase() == 'referral';
    final isHelp =
        submission.flow.code.toLowerCase() == 'help' ||
        submission.flow.code.toLowerCase() == 'advice';
    final typeTag = submission.type.name.isNotEmpty
        ? submission.type.name
        : 'Category';
    final geoTag = submission.geography != null
        ? _capitalize(submission.geography)
        : (submission.customAnswers['referral_geography'] != null
              ? _capitalize(
                  submission.customAnswers['referral_geography'].toString(),
                )
              : '');
    final stageTag = submission.businessStage != null
        ? '${_capitalize(submission.businessStage)} stage'
        : '';
    final timingTag =
        submission.timeline != null && submission.timeline!.isNotEmpty
        ? _capitalize(submission.timeline)
        : (submission.customAnswers['help_timing'] != null
              ? _capitalize(submission.customAnswers['help_timing'].toString())
              : '');

    final referralReason = (submission.customAnswers['referral_reason'] ?? '')
        .toString()
        .trim();
    final referralOffer = (submission.customAnswers['what_i_offer'] ?? '')
        .toString()
        .trim();

    final doneDefinition =
        (submission.customAnswers['done_definition'] ??
                submission.expectedOutcome ??
                '')
            .toString()
            .trim();
    final helpDuration = (submission.customAnswers['help_duration'] ?? '')
        .toString()
        .trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tags
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildTag(typeTag),
              if (isHelp && timingTag.isNotEmpty) _buildAmberTag(timingTag),
              if (geoTag.isNotEmpty) _buildTag(geoTag),
              if (stageTag.isNotEmpty) _buildTag(stageTag),
              if (!isHelp && timingTag.isNotEmpty) _buildTag(timingTag),
            ],
          ),
          const SizedBox(height: 14),
          // Heading / Goal
          Text(
            _expandFullForms(
              submission.effectiveGoal.isNotEmpty
                  ? submission.effectiveGoal
                  : 'Looking for ${submission.type.name} to collaborate with peers',
            ),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
              color: titleColor,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          if (isHelp &&
              (doneDefinition.isNotEmpty || helpDuration.isNotEmpty)) ...[
            Text(
              [
                    if (doneDefinition.isNotEmpty)
                      (doneDefinition.toLowerCase().startsWith('done:')
                          ? doneDefinition
                          : 'Done: $doneDefinition'),
                    if (helpDuration.isNotEmpty) helpDuration,
                  ].join('. ') +
                  (helpDuration.endsWith('.') ? '' : '.'),
              style: TextStyle(fontSize: 14.5, color: bodyColor, height: 1.45),
            ),
          ] else if (isReferral &&
              (referralReason.isNotEmpty || referralOffer.isNotEmpty)) ...[
            Text(
              [
                if (referralReason.isNotEmpty) referralReason,
                if (referralOffer.isNotEmpty)
                  (referralOffer.toLowerCase().startsWith('happy to') ||
                          referralOffer.toLowerCase().startsWith('offer') ||
                          referralOffer.toLowerCase().startsWith('can give') ||
                          referralOffer.toLowerCase().startsWith('open to'))
                      ? referralOffer
                      : 'Happy to return the favour with $referralOffer',
              ].join('. '),
              style: TextStyle(fontSize: 14.5, color: bodyColor, height: 1.45),
            ),
          ] else ...[
            if (submission.whatIBring.isNotEmpty) ...[
              RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 14, color: bodyColor, height: 1.4),
                  children: [
                    TextSpan(
                      text: 'I bring: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                    ),
                    TextSpan(text: _formatList(submission.whatIBring)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (submission.whatINeed.isNotEmpty) ...[
              RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 14, color: bodyColor, height: 1.4),
                  children: [
                    TextSpan(
                      text: 'I need: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                    ),
                    TextSpan(text: _formatList(submission.whatINeed)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
            // Custom dynamic answers (for Help, Collaborator, etc.)
            ...submission.customAnswers.entries
                .where(
                  (e) =>
                      e.key != 'referral_reason' &&
                      e.key != 'what_i_offer' &&
                      e.key != 'who_to_meet' &&
                      e.key != 'referral_geography' &&
                      e.key != 'referral_industry' &&
                      e.key != 'industry' &&
                      e.key != 'geography' &&
                      e.key != 'business_stage' &&
                      e.key != 'timeline' &&
                      e.key != 'help_timing' &&
                      e.key != 'help_duration' &&
                      e.value != null &&
                      e.value.toString().trim().isNotEmpty,
                )
                .map((e) {
                  final label = _capitalize(e.key);
                  final value = e.value is List
                      ? _formatList(e.value)
                      : _expandFullForms(e.value.toString());
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 14,
                          color: bodyColor,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(
                            text: '$label: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: titleColor,
                            ),
                          ),
                          TextSpan(text: value),
                        ],
                      ),
                    ),
                  );
                }),
          ],
        ],
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: AppColor.badgeBlueBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColor.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildAmberTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFFB45309),
        ),
      ),
    );
  }
}
