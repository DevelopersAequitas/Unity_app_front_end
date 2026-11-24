import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/last_month_activity_entity.dart';

class ActivityScriptCard extends StatefulWidget {
  final LastMonthActivityEntity activity;

  const ActivityScriptCard({super.key, required this.activity});

  @override
  State<ActivityScriptCard> createState() => _ActivityScriptCardState();
}

class _ActivityScriptCardState extends State<ActivityScriptCard> {
  bool _showAllChecklist = false;

  void _copyStatement(BuildContext context) {
    Clipboard.setData(ClipboardData(text: widget.activity.buildFullScript()));
    AppSnackBar.showSuccess(context, 'Full script copied to clipboard!');
  }

  void _shareStatement() {
    final footer = InviteShareHelper.getInviteFooter();
    SharePlus.instance.share(
      ShareParams(
        text:
            '🎙️ Monthly Activity Script (${widget.activity.periodName}):\n\n${widget.activity.buildFullScript()}\n\n$footer',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activity = widget.activity;
    final checklist = activity.effectiveChecklist;
    final visibleChecklist = (_showAllChecklist || checklist.length <= 3)
        ? checklist
        : checklist.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'MONTHLY ACTIVITY SCRIPT',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 17,
                      color: AppColor.primaryBlue,
                    ),
                    tooltip: 'Copy Full Script',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: () => _copyStatement(context),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.share_outlined,
                      size: 17,
                      color: AppColor.primaryBlue,
                    ),
                    tooltip: 'Share Script',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: _shareStatement,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Hello Peers,',
            style: AppTypography.titleSmall.copyWith(
              color: isDark
                  ? AppColor.darkTextPrimary
                  : AppColor.lightTextPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          if (activity.userName.isNotEmpty)
            _buildParagraph(
              activity.businessName.isNotEmpty
                  ? 'I am ${activity.userName} representing ${activity.businessName}.'
                  : 'I am ${activity.userName}.',
              isDark,
            ),
          _buildParagraph(
            'Here is my collaboration and activity summary for ${activity.periodName}:',
            isDark,
          ),
            if ((activity.totalBusinessDone ?? 0.0) > 0)
              _buildParagraph(
                'Generated ${LastMonthActivityEntity.formatCurrency(activity.totalBusinessDone ?? 0.0)} in business collaborations with peers.',
                isDark,
              ),
          if (checklist.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...visibleChecklist.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(
                        color: AppColor.primaryBlue,
                        fontSize: 11,
                      ),
                    ),
                    Expanded(
                      child: _buildParagraph(item, isDark, marginBottom: 0),
                    ),
                  ],
                ),
              ),
            ),
            if (checklist.length > 3)
              GestureDetector(
                onTap: () =>
                    setState(() => _showAllChecklist = !_showAllChecklist),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _showAllChecklist
                            ? 'Show less'
                            : 'Show ${checklist.length - 3} more activities',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColor.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        _showAllChecklist
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 13,
                        color: AppColor.primaryBlue,
                      ),
                    ],
                  ),
                ),
              ),
          ] else if (activity.gratitudeStatement.isNotEmpty) ...[
            _buildParagraph(activity.gratitudeStatement, isDark),
          ],
          const SizedBox(height: 6),
          Text(
            'Thank you Peers for the support, referrals, collaboration, and opportunities!',
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColor.darkTextSecondary
                  : AppColor.lightTextSecondary,
              fontStyle: FontStyle.italic,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParagraph(String text, bool isDark, {double marginBottom = 4}) {
    return Padding(
      padding: EdgeInsets.only(bottom: marginBottom),
      child: Text(
        text,
        style: AppTypography.bodySmall.copyWith(
          color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
          fontSize: 11.5,
          height: 1.35,
        ),
      ),
    );
  }
}
