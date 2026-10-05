import 'package:flutter/material.dart';
import '../../../asks/presentation/widgets/ask_share_helper.dart';
import '../../../../core/utils/post_share_helper.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../utils/timeline_post_sync_helper.dart';
import 'post_comments_bottom_sheet.dart';
import 'post_likes_bottom_sheet.dart';
import 'timeline_ask_card.dart';
import 'timeline_collaboration_card.dart';
import 'timeline_impact_card.dart';
import 'timeline_standard_card.dart';

class TimelineCard extends StatelessWidget {
  final TimelineItemEntity item;
  final bool autoPlay;
  final VoidCallback? onLikeTap;
  final VoidCallback? onLikesCountTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onSaveTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onAuthorTap;

  const TimelineCard({
    super.key,
    required this.item,
    this.autoPlay = true,
    this.onLikeTap,
    this.onLikesCountTap,
    this.onCommentTap,
    this.onSaveTap,
    this.onShareTap,
    this.onAuthorTap,
  });

  void _handleDefaultCommentTap(BuildContext context) {
    PostCommentsBottomSheet.show(
      context,
      postId: item.id,
      totalComments: item.commentsCount,
      onCommentAdded: () {
        TimelinePostSyncHelper.incrementCommentCount(context, item.id);
      },
    );
  }

  void _handleDefaultLikesTap(BuildContext context) {
    PostLikesBottomSheet.show(
      context,
      postId: item.id,
      totalLikes: item.likesCount,
    );
  }

  void _handleDefaultShareTap() {
    if (item.resolvedType == TimelineItemType.askPost) {
      final ask = item.askData ?? {};
      final askId = (ask['id'] ?? item.id).toString();
      final title = (ask['title'] ?? item.contentText).toString();
      final flowMap = ask['flow'] is Map ? ask['flow'] as Map : {};
      final typeMap = ask['type'] is Map ? ask['type'] as Map : {};
      AskShareHelper.shareTimelineAsk(
        askId: askId,
        title: title,
        flowName: flowMap['name']?.toString(),
        typeName: typeMap['name']?.toString(),
      );
    } else {
      PostShareHelper.sharePost(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final likeHandler = onLikeTap ?? () => TimelinePostSyncHelper.toggleLike(context, item);
    final saveHandler = onSaveTap ?? () => TimelinePostSyncHelper.toggleSave(context, item);
    final commentHandler = onCommentTap ?? () => _handleDefaultCommentTap(context);
    final likesHandler = onLikesCountTap ?? (item.likesCount > 0 ? () => _handleDefaultLikesTap(context) : null);
    final shareHandler = onShareTap ?? _handleDefaultShareTap;
    final authorHandler = onAuthorTap ?? () => TimelinePostSyncHelper.handleAuthorTap(context, item.author);

    Widget cardWidget;
    switch (item.resolvedType) {
      case TimelineItemType.impactActivity:
        cardWidget = TimelineImpactCard(
          item: item,
          onLikeTap: likeHandler,
          onLikesCountTap: likesHandler,
          onCommentTap: commentHandler,
          onSaveTap: saveHandler,
          onShareTap: shareHandler,
          onAuthorTap: authorHandler,
        );
        break;
      case TimelineItemType.askPost:
        cardWidget = TimelineAskCard(
          item: item,
          onLikeTap: likeHandler,
          onLikesCountTap: likesHandler,
          onCommentTap: commentHandler,
          onSaveTap: saveHandler,
          onShareTap: shareHandler,
          onAuthorTap: authorHandler,
        );
        break;
      case TimelineItemType.collaborationPost:
        cardWidget = TimelineCollaborationCard(
          item: item,
          onLikeTap: likeHandler,
          onLikesCountTap: likesHandler,
          onCommentTap: commentHandler,
          onSaveTap: saveHandler,
          onShareTap: shareHandler,
          onAuthorTap: authorHandler,
        );
        break;
      case TimelineItemType.lifeImpactRecognition:
      case TimelineItemType.standardPost:
        return TimelineStandardCard(
          item: item,
          autoPlay: autoPlay,
          onLikeTap: likeHandler,
          onLikesCountTap: likesHandler,
          onCommentTap: commentHandler,
          onSaveTap: saveHandler,
          onShareTap: shareHandler,
          onAuthorTap: authorHandler,
        );
    }

    // For impact/ask/collaboration cards: wrap with double-tap gesture to like
    return GestureDetector(
      onDoubleTap: () {
        if (!item.isLikedByMe) {
          likeHandler();
        }
      },
      behavior: HitTestBehavior.deferToChild,
      child: cardWidget,
    );
  }
}
