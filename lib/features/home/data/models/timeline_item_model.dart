import 'package:unity_app/features/home/domain/entities/post_comment_entity.dart';
import 'package:unity_app/features/home/domain/entities/post_like_entity.dart';

import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../../domain/entities/timeline_media_entity.dart';
import 'post_comment_model.dart';
import 'post_like_model.dart';
import 'timeline_author_model.dart';
import 'timeline_collaboration_model.dart';
import 'timeline_impact_model.dart';
import 'timeline_media_model.dart';
import 'timeline_mention_model.dart';

class TimelineItemModel {
  final String id;
  final String type;
  final String? postType;
  final String contentText;
  final bool isVerified;
  final List<TimelineMediaModel> media;
  final List<String> tags;
  final List<TimelineMentionModel> mentions;
  final TimelineAuthorModel? author;
  final int likesCount;
  final int commentsCount;
  final int savesCount;
  final bool isLikedByMe;
  final bool isSaved;
  final bool isWishedByMe;
  final String createdAt;
  final TimelineCollaborationModel? acceptedBy;
  final TimelineImpactModel? impact;
  final Map<String, dynamic>? askData;
  final List<PostCommentModel> latestComments;
  final List<PostLikeModel> recentLikes;
  final String? previewLikerName;
  final String? previewCommentUser;
  final String? previewCommentText;

  const TimelineItemModel({
    required this.id,
    required this.type,
    this.postType,
    required this.contentText,
    this.isVerified = false,
    this.media = const [],
    this.tags = const [],
    this.mentions = const [],
    this.author,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.savesCount = 0,
    this.isLikedByMe = false,
    this.isSaved = false,
    this.isWishedByMe = false,
    required this.createdAt,
    this.acceptedBy,
    this.impact,
    this.askData,
    this.latestComments = const [],
    this.recentLikes = const [],
    this.previewLikerName,
    this.previewCommentUser,
    this.previewCommentText,
  });

  factory TimelineItemModel.fromJson(Map<String, dynamic> json) {
    // ── Safe Author Extraction ──
    final rawAuthor =
        json['author'] ??
        json['user'] ??
        json['member'] ??
        json['creator'] ??
        json['peer'] ??
        json['owner'] ??
        (json['user_id'] != null ||
                json['display_name'] != null ||
                json['user_name'] != null
            ? json
            : null);
    final authorMap = rawAuthor is Map
        ? Map<String, dynamic>.from(rawAuthor)
        : null;

    // ── Safe Accepted By & Impact & Ask ──
    final rawAccepted = json['accepted_by'];
    final acceptedMap = rawAccepted is Map
        ? Map<String, dynamic>.from(rawAccepted)
        : null;
    final rawImpact = json['impact'];
    final impactMap = rawImpact is Map
        ? Map<String, dynamic>.from(rawImpact)
        : null;
    final rawAsk = json['ask'];
    final askMap = rawAsk is Map ? Map<String, dynamic>.from(rawAsk) : null;

    // ── Robust Media Collection ──
    final List<TimelineMediaModel> parsedMedia = [];

    void addMediaCandidate(dynamic item) {
      if (item == null) return;
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        final model = TimelineMediaModel.fromJson(map);
        if (model.url.isNotEmpty &&
            !parsedMedia.any((m) => m.url == model.url)) {
          parsedMedia.add(model);
        }
      } else if (item is String && item.trim().isNotEmpty) {
        final resolved = MediaUrlUtils.resolve(item.trim());
        if (resolved.isNotEmpty && !parsedMedia.any((m) => m.url == resolved)) {
          final isVid =
              resolved.toLowerCase().contains('.mp4') ||
              resolved.toLowerCase().contains('.mov') ||
              resolved.toLowerCase().contains('.m3u8');
          parsedMedia.add(
            TimelineMediaModel(
              url: resolved,
              type: isVid ? MediaType.video : MediaType.image,
            ),
          );
        }
      }
    }

    final rawMedia =
        json['media'] ??
        json['creative_media'] ??
        json['creatives'] ??
        json['attachments'] ??
        json['files'] ??
        json['images'] ??
        json['photos'] ??
        json['post_media'];

    if (rawMedia is List) {
      for (final m in rawMedia) {
        addMediaCandidate(m);
      }
    } else if (rawMedia != null) {
      addMediaCandidate(rawMedia);
    }

    // Direct image / video fallbacks if parsedMedia is still empty
    if (parsedMedia.isEmpty) {
      final directImage =
          json['image'] ??
          json['image_url'] ??
          json['imageUrl'] ??
          json['file_url'] ??
          json['media_url'] ??
          json['creative_url'] ??
          json['creative_image'] ??
          json['creative_image_url'];
      if (directImage != null) {
        addMediaCandidate(directImage);
      }
    }

    if (parsedMedia.isEmpty) {
      final directVideo =
          json['video_url'] ?? json['videoUrl'] ?? json['video'];
      if (directVideo != null) {
        addMediaCandidate(directVideo);
      }
    }

    if (parsedMedia.isEmpty && json['activity_creative'] != null) {
      addMediaCandidate(json['activity_creative']);
    }

    if (parsedMedia.isEmpty && json['file_id'] != null) {
      addMediaCandidate(json['file_id']);
    }

    if (parsedMedia.isEmpty && json['media_file_id'] != null) {
      addMediaCandidate(json['media_file_id']);
    }

    if (parsedMedia.isEmpty && json['creative_file_id'] != null) {
      addMediaCandidate(json['creative_file_id']);
    }

    // ── Safe Mentions ──
    final List<TimelineMentionModel> parsedMentions = [];
    final rawMentions =
        json['mentions'] ??
        json['tagged_peers'] ??
        json['tagged_users'] ??
        json['mentioned_peers'] ??
        json['peers'];
    if (rawMentions is List) {
      for (final m in rawMentions) {
        if (m is Map) {
          parsedMentions.add(
            TimelineMentionModel.fromJson(Map<String, dynamic>.from(m)),
          );
        }
      }
    }

    // ── Safe Tags ──
    final List<String> parsedTags = [];
    final rawTags = json['tags'];
    if (rawTags is List) {
      parsedTags.addAll(rawTags.map((t) => t.toString()));
    } else if (rawTags is String && rawTags.isNotEmpty) {
      parsedTags.addAll(
        rawTags.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty),
      );
    }

    // ── Safe Latest Comments ──
    final List<PostCommentModel> parsedLatestComments = [];
    final rawComments =
        json['latest_comments'] ??
        json['recent_comments'] ??
        json['top_comments'] ??
        json['comments_preview'];
    if (rawComments is List) {
      for (final c in rawComments) {
        if (c is Map) {
          parsedLatestComments.add(
            PostCommentModel.fromJson(Map<String, dynamic>.from(c)),
          );
        }
      }
    } else if (rawComments is Map) {
      parsedLatestComments.add(
        PostCommentModel.fromJson(Map<String, dynamic>.from(rawComments)),
      );
    }

    // ── Safe Recent Likes ──
    final List<PostLikeModel> parsedRecentLikes = [];
    final rawLikes =
        json['recent_likes'] ??
        json['latest_likes'] ??
        json['liked_by_users'] ??
        json['likes_preview'];
    if (rawLikes is List) {
      for (final l in rawLikes) {
        if (l is Map) {
          parsedRecentLikes.add(
            PostLikeModel.fromJson(Map<String, dynamic>.from(l)),
          );
        }
      }
    } else if (rawLikes is Map) {
      parsedRecentLikes.add(
        PostLikeModel.fromJson(Map<String, dynamic>.from(rawLikes)),
      );
    }

    final previewLikerName =
        json['preview_liker_name']?.toString() ??
        json['latest_liker_name']?.toString() ??
        json['first_liker_name']?.toString() ??
        (parsedRecentLikes.isNotEmpty
            ? parsedRecentLikes.first.displayName
            : null);

    final previewCommentUser =
        json['preview_comment_user']?.toString() ??
        json['latest_comment_user']?.toString() ??
        (parsedLatestComments.isNotEmpty
            ? parsedLatestComments.first.displayName
            : null);

    final previewCommentText =
        json['preview_comment_text']?.toString() ??
        json['latest_comment_text']?.toString() ??
        json['top_comment_text']?.toString() ??
        (parsedLatestComments.isNotEmpty
            ? parsedLatestComments.first.content
            : null);

    return TimelineItemModel(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? json['source_type'] ?? 'post').toString(),
      postType: json['post_type'] as String?,
      contentText:
          (json['content_text'] ??
                  json['content'] ??
                  json['caption'] ??
                  json['text'] ??
                  json['description'] ??
                  json['title'] ??
                  '')
              .toString(),
      isVerified: json['is_verified'] as bool? ?? false,
      media: parsedMedia,
      tags: parsedTags,
      mentions: parsedMentions,
      author: authorMap != null
          ? TimelineAuthorModel.fromJson({
              'is_verified': json['is_verified'],
              ...authorMap,
            })
          : null,
      likesCount:
          (json['likes_count'] ??
                  json['like_count'] ??
                  json['likes'] ??
                  json['total_likes'] as num?)
              ?.toInt() ??
          0,
      commentsCount:
          (json['comments_count'] ??
                  json['comment_count'] ??
                  json['comments'] ??
                  json['total_comments'] as num?)
              ?.toInt() ??
          0,
      savesCount:
          (json['saves_count'] ??
                  json['save_count'] ??
                  json['saves'] ??
                  json['bookmarks_count'] as num?)
              ?.toInt() ??
          0,
      isLikedByMe:
          (json['is_liked_by_me'] == true ||
          json['is_liked_by_me'] == 1 ||
          json['is_liked'] == true ||
          json['is_liked'] == 1 ||
          json['isLiked'] == true ||
          json['isLikedByMe'] == true ||
          json['is_like'] == true ||
          json['is_like'] == 1),
      isSaved:
          (json['is_saved'] == true ||
          json['is_saved'] == 1 ||
          json['is_saved_by_me'] == true ||
          json['is_saved_by_me'] == 1 ||
          json['isSaved'] == true ||
          json['is_bookmark'] == true ||
          json['is_bookmark'] == 1),
      isWishedByMe:
          (json['is_wished_by_me'] == true ||
          json['is_wished_by_me'] == 1 ||
          json['isWishedByMe'] == true ||
          json['has_wished'] == true ||
          json['has_wished'] == 1 ||
          json['hasWished'] == true ||
          json['is_wished'] == true ||
          json['is_wished'] == 1 ||
          json['wished_by_me'] == true ||
          json['wished_by_me'] == 1),
      createdAt:
          (json['created_at'] ??
                  json['createdAt'] ??
                  json['date'] ??
                  json['posted_at'] ??
                  askMap?['created_at'] ??
                  askMap?['createdAt'] ??
                  impactMap?['created_at'] ??
                  impactMap?['createdAt'] ??
                  '')
              .toString(),
      acceptedBy: acceptedMap != null
          ? TimelineCollaborationModel.fromJson(acceptedMap)
          : null,
      impact: impactMap != null
          ? TimelineImpactModel.fromJson(impactMap)
          : null,
      askData: askMap,
      latestComments: parsedLatestComments,
      recentLikes: parsedRecentLikes,
      previewLikerName: previewLikerName,
      previewCommentUser: previewCommentUser,
      previewCommentText: previewCommentText,
    );
  }

  TimelineItemEntity toEntity() {
    return TimelineItemEntity(
      id: id,
      type: type,
      postType: postType,
      contentText: contentText,
      isVerified: isVerified,
      media: media.map((m) => m.toEntity()).toList(),
      tags: tags,
      mentions: mentions.map((m) => m.toEntity()).toList(),
      author: author?.toEntity(),
      likesCount: likesCount,
      commentsCount: commentsCount,
      savesCount: savesCount,
      isLikedByMe: isLikedByMe,
      isSaved: isSaved,
      isWishedByMe: isWishedByMe,
      createdAt: createdAt,
      acceptedBy: acceptedBy?.toEntity(),
      impact: impact?.toEntity(),
      askData: askData,
      latestComments: latestComments
          .map((m) => m as PostCommentEntity)
          .toList(),
      recentLikes: recentLikes.map((m) => m as PostLikeEntity).toList(),
      previewLikerName: previewLikerName,
      previewCommentUser: previewCommentUser,
      previewCommentText: previewCommentText,
    );
  }
}
