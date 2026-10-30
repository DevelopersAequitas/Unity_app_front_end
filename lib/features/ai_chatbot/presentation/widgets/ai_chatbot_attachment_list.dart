import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/ai_chat_attachment_entity.dart';
import 'ai_chat_formatted_text.dart';

class AiChatbotAttachmentList extends StatelessWidget {
  final List<AiChatAttachmentEntity> attachments;
  final void Function(AiChatAttachmentItemEntity item) onItemTap;

  const AiChatbotAttachmentList({
    super.key,
    required this.attachments,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final seenKeys = <String>{};
    final uniqueButtons = <AiChatAttachmentItemEntity>[];
    final cardGroups = <AiChatAttachmentEntity>[];

    for (final att in attachments) {
      if (att.items.isEmpty) continue;
      if (att.type == 'action_buttons') {
        for (final item in att.items) {
          final label = AiChatFormattedText.normalizePeerTerms(
            item.title.isNotEmpty ? item.title : item.buttonLabel,
          ).trim();
          if (label.isEmpty) continue;
          final lKey = label.toLowerCase();
          final rKey = (item.route ?? '').trim().toLowerCase();
          final isDupRoute = rKey.isNotEmpty && rKey != '/peers' && rKey != '/peer-profile' && seenKeys.contains(rKey);
          if (seenKeys.contains(lKey) || isDupRoute) continue;
          seenKeys.add(lKey);
          if (rKey.isNotEmpty) seenKeys.add(rKey);
          uniqueButtons.add(item);
        }
      } else {
        cardGroups.add(att);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in cardGroups)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: group.items.take(5).map((item) {
                final cleanTitle = AiChatFormattedText.normalizePeerTerms(item.title);
                final cleanSub = AiChatFormattedText.normalizePeerTerms(
                  [item.subtitle, item.meta].where((s) => s.isNotEmpty).join(' • '),
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => onItemTap(item),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColor.primaryBlue.withValues(alpha: 0.1)),
                            child: Icon(
                              (group.type == 'event_list' || item.route == '/event-detail') ? Icons.event_available_outlined : Icons.person_outline,
                              size: 20,
                              color: AppColor.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(cleanTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyLarge.copyWith(color: textPrimary, fontWeight: FontWeight.w500)),
                                if (cleanSub.isNotEmpty) Text(cleanSub, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodySmall.copyWith(color: textSecondary)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_outlined, size: 20, color: AppColor.primaryBlue),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        if (uniqueButtons.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: uniqueButtons.take(5).map((item) {
                final label = AiChatFormattedText.normalizePeerTerms(item.title.isNotEmpty ? item.title : item.buttonLabel);
                return SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: () => onItemTap(item),
                    icon: const Icon(Icons.open_in_new_outlined, size: 20, color: AppColor.primaryBlue),
                    label: Text(label, style: AppTypography.bodySmall.copyWith(color: AppColor.primaryBlue, fontWeight: FontWeight.w500)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColor.primaryBlue), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
