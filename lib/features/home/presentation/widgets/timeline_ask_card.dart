import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../asks/presentation/bloc/peers_feed/peers_feed_bloc.dart';
import '../../../asks/presentation/bloc/peers_feed/peers_feed_event.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../utils/timeline_ask_helper.dart';
import 'mention_text_view.dart';
import 'post_options_bottom_sheet.dart';
import 'timeline_author_row.dart';
import 'timeline_interaction_bar.dart';
import 'timeline_post_engagement_section.dart';

class TimelineAskCard extends StatefulWidget {
  final TimelineItemEntity item;
  final VoidCallback? onLikeTap;
  final VoidCallback? onLikesCountTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onSaveTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onAuthorTap;

  const TimelineAskCard({
    super.key,
    required this.item,
    this.onLikeTap,
    this.onLikesCountTap,
    this.onCommentTap,
    this.onSaveTap,
    this.onShareTap,
    this.onAuthorTap,
  });

  @override
  State<TimelineAskCard> createState() => _TimelineAskCardState();
}

class _TimelineAskCardState extends State<TimelineAskCard> {
  bool _isCongratulated = false;

  void _handleCongratulate() {
    if (_isCongratulated) return;
    setState(() => _isCongratulated = true);
    final ask = widget.item.askData ?? {};
    final askId = (ask['id'] ?? widget.item.id).toString();

    try {
      context.read<PeersFeedBloc>().add(
        PeersFeedCongratulateRequested(
          askId: askId,
          comment: 'Congratulations! 🎉',
        ),
      );
    } catch (_) {}

    AppSnackBar.showSuccess(context, 'Congratulated! Added your reaction 🎉');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final secondaryTextColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final ask = widget.item.askData ?? {};
    final status = (ask['status'] ?? '').toString().toLowerCase();
    final isFulfilled =
        status == 'fulfilled' ||
        status == 'completed' ||
        widget.item.tags.contains('fulfilled') ||
        widget.item.tags.contains('ask_fulfilled') ||
        widget.item.tags.contains('deal_closed');

    ProfileEntity? profile;
    try {
      profile = context.read<ProfileBloc>().state.profile;
    } catch (_) {}
    final currentUserId = profile?.userId ?? profile?.id ?? '';
    final creator = ask['creator'] is Map ? ask['creator'] as Map : {};
    final askUserId = (ask['user_id'] ?? creator['id'] ?? '').toString();
    final authorId = widget.item.author?.id ?? '';
    final isMyPost =
        (currentUserId.isNotEmpty &&
            ((authorId.isNotEmpty && currentUserId == authorId) ||
                (askUserId.isNotEmpty && currentUserId == askUserId))) ||
        (profile != null &&
            ((widget.item.author?.displayName != null &&
                    widget.item.author!.displayName.isNotEmpty &&
                    widget.item.author!.displayName == profile.displayName) ||
                (creator['name'] != null &&
                    creator['name'].toString().isNotEmpty &&
                    creator['name'].toString() == profile.displayName)));

    final flowMap = ask['flow'] is Map ? ask['flow'] as Map : {};
    final typeMap = ask['type'] is Map ? ask['type'] as Map : {};
    final flowName = (flowMap['name'] ?? '').toString().trim();
    final typeName =
        (typeMap['name'] ??
                typeMap['label'] ??
                (flowName.isNotEmpty ? flowName : 'Collaboration'))
            .toString()
            .trim();
    final title = (ask['title'] ?? widget.item.contentText).toString().trim();

    final answers = ask['answers_by_key'] is Map
        ? ask['answers_by_key'] as Map
        : {};
    final rawTiming =
        (answers['help_timing'] ?? answers['timeline'] ?? ask['timeline'] ?? '')
            .toString();
    final timingLabel = TimelineAskHelper.formatTiming(rawTiming);

    final designation =
        (creator['designation'] ??
                creator['company_name'] ??
                widget.item.author?.designation ??
                widget.item.author?.companyName ??
                '')
            .toString()
            .trim();
    final city = (creator['city'] ?? creator['location'] ?? '')
        .toString()
        .split(',')
        .first
        .trim();
    final responseCount = ask['response_count'] as num?;
    final responseStatus = responseCount != null && responseCount > 0
        ? '$responseCount response${responseCount > 1 ? 's' : ''}'
        : 'No response yet';

    final metaSegments = [
      if (designation.isNotEmpty) designation,
      if (city.isNotEmpty) city,
      responseStatus,
    ];

    final isAmberTiming =
        timingLabel.toLowerCase().contains('week') ||
        timingLabel.toLowerCase().contains('today');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
            width: 0.8,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TimelineAuthorRow(
            author: widget.item.author,
            createdAt: widget.item.createdAt,
            onMoreTap: () =>
                PostOptionsBottomSheet.show(context, item: widget.item),
            onAuthorTap: widget.onAuthorTap,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (isFulfilled)
                _buildTag(
                  'Ask Fulfilled',
                  AppColor.primaryBlue,
                  AppColor.badgeBlueBg,
                )
              else ...[
                if (flowName.isNotEmpty &&
                    flowName.toLowerCase() != typeName.toLowerCase())
                  _buildTag(
                    flowName,
                    isDark ? AppColor.primaryBlue : const Color(0xFF1E3A8A),
                    isDark
                        ? AppColor.darkSurfaceSubtle
                        : const Color(0xFFDBEAFE),
                  ),
                _buildTag(typeName, AppColor.primaryBlue, AppColor.badgeBlueBg),
                _buildTag(
                  timingLabel,
                  isAmberTiming
                      ? const Color(0xFFB45309)
                      : AppColor.primaryBlue,
                  isAmberTiming
                      ? const Color(0xFFFEF3C7)
                      : AppColor.badgeBlueBg,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          MentionTextView(
            text: title.isNotEmpty ? title : 'Collaboration Ask',
            mentions: widget.item.mentions,
            maxLines: 4,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: primaryTextColor,
              height: 1.4,
            ),
          ),
          if (metaSegments.isNotEmpty && !isFulfilled) ...[
            const SizedBox(height: 4),
            Text(
              metaSegments.join(' · '),
              style: TextStyle(fontSize: 12.5, color: secondaryTextColor),
            ),
          ] else if (isFulfilled) ...[
            const SizedBox(height: 6),
            () {
              final helpedBy = ask['helped_by'] is Map
                  ? ask['helped_by'] as Map
                  : (widget.item.acceptedBy != null
                        ? {
                            'name': widget.item.acceptedBy!.name,
                            'company': widget.item.acceptedBy!.companyName,
                          }
                        : null);
              final helperName =
                  (helpedBy?['name'] ?? helpedBy?['display_name'] ?? '')
                      .toString();
              final helperCompany =
                  (helpedBy?['company_name'] ?? helpedBy?['company'] ?? '')
                      .toString();
              if (helperName.isNotEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColor.darkSurfaceSubtle
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.handshake_rounded,
                        size: 16,
                        color: AppColor.primaryBlue,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Fulfilled with help from $helperName${helperCompany.isNotEmpty ? ' ($helperCompany)' : ''}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: primaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }(),
          ],
          const SizedBox(height: 12),
          if (isFulfilled) ...[
            if (!isMyPost)
              Row(
                children: [
                  _buildActionPill(
                    _isCongratulated ? 'Congratulated 🎉' : 'Congratulate',
                    _isCongratulated
                        ? Icons.celebration
                        : Icons.celebration_outlined,
                    _handleCongratulate,
                    isDark,
                    isHighlighted: _isCongratulated,
                  ),
                ],
              ),
          ] else if (!isMyPost)
            SizedBox(
              height: 38,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton.icon(
                  onPressed: () =>
                      TimelineAskHelper.handleICanHelp(context, widget.item),
                  icon: const Icon(
                    Icons.handshake_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'I Can Help',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 38,
              child: OutlinedButton.icon(
                onPressed: () =>
                    TimelineAskHelper.handleViewMyAsk(context, widget.item),
                icon: const Icon(Icons.remove_red_eye_outlined, size: 16),
                label: const Text(
                  'View My Ask & Responses',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColor.primaryBlue,
                  side: BorderSide(
                    color: AppColor.primaryBlue.withValues(alpha: 0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          TimelineInteractionBar(
            likesCount: widget.item.likesCount,
            commentsCount: widget.item.commentsCount,
            savesCount: widget.item.savesCount,
            isLiked: widget.item.isLikedByMe,
            isSaved: widget.item.isSaved,
            onLikeTap: widget.onLikeTap,
            onLikesCountTap: widget.onLikesCountTap,
            onCommentTap: widget.onCommentTap,
            onSaveTap: widget.onSaveTap,
            onShareTap: widget.onShareTap,
          ),
          const SizedBox(height: 6),
          TimelinePostEngagementSection(
            item: widget.item,
            onLikesCountTap: widget.onLikesCountTap,
            onCommentTap: widget.onCommentTap,
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildActionPill(
    String label,
    IconData icon,
    VoidCallback? onTap,
    bool isDark, {
    bool isHighlighted = false,
  }) {
    final bgColor = isHighlighted
        ? null
        : (isDark ? AppColor.darkSurfaceSubtle : const Color(0xFFF1F5F9));
    final fgColor = isHighlighted
        ? Colors.white
        : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155));
    final iconColor = isHighlighted
        ? Colors.white
        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          gradient: isHighlighted ? AppColor.brandGradient : null,
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
