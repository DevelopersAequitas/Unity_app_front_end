import 'dart:convert';
import '../../domain/entities/ai_chat_attachment_entity.dart';
import '../../domain/entities/ai_chat_message_entity.dart';
import 'ai_chat_action_enricher.dart';

class AiChatAttachmentItemModel {
  final String id;
  final String title;
  final String subtitle;
  final String meta;
  final String? imageUrl;
  final String? route;
  final Map<String, dynamic>? routeParams;
  final String buttonLabel;

  const AiChatAttachmentItemModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.meta = '',
    this.imageUrl,
    this.route,
    this.routeParams,
    this.buttonLabel = 'View Details',
  });

  factory AiChatAttachmentItemModel.fromJson(Map<String, dynamic> json) {
    final nestedParams = json['params'] is Map
        ? Map<String, dynamic>.from(json['params'] as Map)
        : (json['route_params'] is Map
            ? Map<String, dynamic>.from(json['route_params'] as Map)
            : null);

    final idVal = (json['id'] ??
            json['peer_id'] ??
            json['peerId'] ??
            json['user_id'] ??
            json['userId'] ??
            json['member_id'] ??
            json['memberId'] ??
            json['event_id'] ??
            json['eventId'] ??
            json['circle_id'] ??
            json['circleId'] ??
            (json['params'] is String ? json['params'] : null) ??
            nestedParams?['peer_id'] ??
            nestedParams?['peerId'] ??
            nestedParams?['user_id'] ??
            nestedParams?['event_id'] ??
            nestedParams?['id'] ??
            '')
        .toString()
        .trim();
    final titleVal = (json['title'] ??
            json['name'] ??
            json['display_name'] ??
            json['label'] ??
            '')
        .toString()
        .trim();
    final subtitleVal = (json['subtitle'] ??
            json['business_category'] ??
            json['designation'] ??
            json['company'] ??
            json['description'] ??
            '')
        .toString()
        .trim();
    final metaVal =
        (json['meta'] ?? json['city'] ?? json['date'] ?? json['status'] ?? '')
            .toString()
            .trim();
    final imgVal = (json['image_url'] ??
            json['imageUrl'] ??
            json['avatar_url'] ??
            json['avatarUrl'] ??
            json['profile_photo_url'])
        ?.toString()
        .trim();

    String? routeVal =
        (json['route'] ?? json['deep_link'] ?? json['deepLink'])
            ?.toString()
            .trim();
    if (routeVal == null || routeVal.isEmpty || routeVal == 'null') {
      final actionVal = (json['action'] ?? titleVal).toString().trim();
      routeVal = AiChatActionEnricher.resolveRouteFromAction(actionVal, idVal);
    }

    Map<String, dynamic>? paramsMap;
    if (json['params'] is Map) {
      paramsMap = Map<String, dynamic>.from(json['params'] as Map);
    } else if (json['route_params'] is Map) {
      paramsMap = Map<String, dynamic>.from(json['route_params'] as Map);
    }

    return AiChatAttachmentItemModel(
      id: idVal,
      title: titleVal,
      subtitle: subtitleVal,
      meta: metaVal,
      imageUrl: (imgVal != null && imgVal.isNotEmpty && imgVal != 'null')
          ? imgVal
          : null,
      route: (routeVal != null && routeVal.isNotEmpty && routeVal != 'null')
          ? routeVal
          : null,
      routeParams: paramsMap,
      buttonLabel: (json['button_label'] ??
              json['buttonLabel'] ??
              json['cta_label'] ??
              json['label'] ??
              'View Details')
          .toString()
          .trim(),
    );
  }

  AiChatAttachmentItemEntity toEntity() {
    return AiChatAttachmentItemEntity(
      id: id,
      title: title,
      subtitle: subtitle,
      meta: meta,
      imageUrl: imageUrl,
      route: route,
      routeParams: routeParams,
      buttonLabel: buttonLabel,
    );
  }
}

class AiChatAttachmentModel {
  final String type;
  final String title;
  final List<AiChatAttachmentItemModel> items;

  const AiChatAttachmentModel({
    required this.type,
    this.title = '',
    this.items = const [],
  });

  factory AiChatAttachmentModel.fromJson(Map<String, dynamic> json) {
    final typeVal = (json['type'] ?? 'cards').toString().trim();
    final titleVal = (json['title'] ?? '').toString().trim();
    final rawItems = json['items'] ?? json['data'] ?? [];
    final List<AiChatAttachmentItemModel> parsedItems = [];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          parsedItems.add(
            AiChatAttachmentItemModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }
    return AiChatAttachmentModel(
      type: typeVal,
      title: titleVal,
      items: parsedItems,
    );
  }

  AiChatAttachmentEntity toEntity() {
    return AiChatAttachmentEntity(
      type: type,
      title: title,
      items: items.map((e) => e.toEntity()).toList(),
    );
  }
}

class AiChatMessageModel {
  final String id;
  final String sessionId;
  final String role;
  final String content;
  final DateTime createdAt;
  final List<AiChatAttachmentModel> attachments;
  final List<String> suggestedFollowUps;
  final String? audioPath;

  const AiChatMessageModel({
    required this.id,
    this.sessionId = '',
    required this.role,
    required this.content,
    required this.createdAt,
    this.attachments = const [],
    this.suggestedFollowUps = const [],
    this.audioPath,
  });

  factory AiChatMessageModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = json;
    if (data['message'] is Map<String, dynamic>) {
      final sessionOuter = data['session_id'] ?? data['sessionId'];
      data = Map<String, dynamic>.from(data['message'] as Map<String, dynamic>);
      if (sessionOuter != null && !data.containsKey('session_id')) {
        data['session_id'] = sessionOuter;
      }
    } else if (data['data'] is Map<String, dynamic>) {
      data = Map<String, dynamic>.from(data['data'] as Map<String, dynamic>);
      if (data['message'] is Map<String, dynamic>) {
        final sessionOuter = data['session_id'] ?? data['sessionId'];
        data =
            Map<String, dynamic>.from(data['message'] as Map<String, dynamic>);
        if (sessionOuter != null && !data.containsKey('session_id')) {
          data['session_id'] = sessionOuter;
        }
      }
    } else if (data['result'] is String || data['output'] is String) {
      final rawStr = (data['result'] ?? data['output']).toString().trim();
      final decoded = _tryDecodeEmbeddedJson(rawStr);
      if (decoded != null) {
        data = decoded;
      } else {
        return AiChatMessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          role: 'assistant',
          content: rawStr,
          createdAt: DateTime.now(),
        );
      }
    }

    String contentStr = (data['reply_markdown'] ??
            data['reply'] ??
            data['content'] ??
            data['text'] ??
            data['answer'] ??
            data['message'] ??
            '')
        .toString()
        .trim();

    if (contentStr.startsWith('{') && contentStr.contains('reply_markdown')) {
      final innerDecoded = _tryDecodeEmbeddedJson(contentStr);
      if (innerDecoded != null) {
        contentStr = (innerDecoded['reply_markdown'] ??
                innerDecoded['content'] ??
                innerDecoded['reply'] ??
                contentStr)
            .toString()
            .trim();
        if (data['attachments'] == null && innerDecoded['attachments'] != null) {
          data['attachments'] = innerDecoded['attachments'];
        }
        if (data['suggested_follow_ups'] == null &&
            innerDecoded['suggested_follow_ups'] != null) {
          data['suggested_follow_ups'] = innerDecoded['suggested_follow_ups'];
        }
      }
    }

    final List<AiChatAttachmentModel> parsedAttachments = [];
    final List<AiChatAttachmentItemModel> flatAttachmentItems = [];
    final rawAttachments = data['attachments'] ?? data['cards'];
    if (rawAttachments is List) {
      for (final att in rawAttachments) {
        if (att is Map) {
          final map = Map<String, dynamic>.from(att);
          if (map['items'] is List || map['data'] is List) {
            parsedAttachments.add(AiChatAttachmentModel.fromJson(map));
          } else {
            final flatItem = AiChatAttachmentItemModel.fromJson(map);
            if (flatItem.title.isNotEmpty || flatItem.route != null) {
              flatAttachmentItems.add(flatItem);
            }
          }
        }
      }
    }
    if (flatAttachmentItems.isNotEmpty) {
      final knownPeers = <String, String>{};
      for (final group in parsedAttachments) {
        for (final item in group.items) {
          if (item.id.isNotEmpty && item.title.isNotEmpty) {
            knownPeers[item.title.toLowerCase().trim()] = item.id;
          }
        }
      }
      final resolvedFlatItems = flatAttachmentItems.map((item) {
        if (item.id.isEmpty && knownPeers.isNotEmpty) {
          final lowerTitle = item.title.toLowerCase();
          for (final entry in knownPeers.entries) {
            if (lowerTitle.contains(entry.key)) {
              return AiChatAttachmentItemModel(
                id: entry.value,
                title: item.title,
                subtitle: item.subtitle,
                meta: item.meta,
                imageUrl: item.imageUrl,
                route: '/peer-profile',
                routeParams: item.routeParams,
                buttonLabel: item.buttonLabel,
              );
            }
          }
        }
        return item;
      }).toList();

      parsedAttachments.add(
        AiChatAttachmentModel(
          type: 'action_buttons',
          items: resolvedFlatItems,
        ),
      );
    }

    final rawActions = data['actions'] ?? data['action_buttons'];
    if (rawActions is List && rawActions.isNotEmpty) {
      final List<AiChatAttachmentItemModel> actionItems = [];
      for (final act in rawActions) {
        if (act is Map) {
          actionItems.add(
            AiChatAttachmentItemModel.fromJson(Map<String, dynamic>.from(act)),
          );
        }
      }
      if (actionItems.isNotEmpty) {
        parsedAttachments.add(
          AiChatAttachmentModel(
            type: 'action_buttons',
            items: actionItems,
          ),
        );
      }
    }

    final List<String> followUps = [];
    final rawFollowUps = data['suggested_follow_ups'] ??
        data['suggestedFollowUps'] ??
        data['follow_ups'] ??
        data['suggestions'];
    if (rawFollowUps is List) {
      for (final f in rawFollowUps) {
        final s = f?.toString().trim() ?? '';
        if (s.isNotEmpty) followUps.add(s);
      }
    }

    final createdStr =
        (data['created_at'] ?? data['createdAt'] ?? '').toString();
    final createdDt =
        DateTime.tryParse(createdStr)?.toLocal() ?? DateTime.now();

    final roleStr = (data['role'] ?? 'assistant').toString();
    final enrichedAttachments = roleStr == 'user'
        ? parsedAttachments
        : AiChatActionEnricher.enrichAttachments(
            content: contentStr,
            existing: parsedAttachments,
          );

    String? audioUrl = (data['audio_url'] ?? data['audioUrl'] ?? data['audio_path'])?.toString().trim();
    if ((audioUrl == null || audioUrl.isEmpty || audioUrl == 'null') && rawAttachments is List) {
      for (final att in rawAttachments) {
        if (att is Map && att['audio_url'] != null) {
          audioUrl = att['audio_url'].toString().trim();
          break;
        }
      }
    }

    return AiChatMessageModel(
      id: (data['id'] ?? DateTime.now().millisecondsSinceEpoch).toString(),
      sessionId: (data['session_id'] ?? data['sessionId'] ?? '').toString(),
      role: roleStr,
      content: contentStr,
      createdAt: createdDt,
      attachments: enrichedAttachments,
      suggestedFollowUps: followUps,
      audioPath: (audioUrl != null && audioUrl.isNotEmpty && audioUrl != 'null') ? audioUrl : null,
    );
  }

  static Map<String, dynamic>? _tryDecodeEmbeddedJson(String raw) {
    try {
      String cleaned = raw.trim();
      if (cleaned.startsWith('```')) {
        cleaned = cleaned
            .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
            .replaceFirst(RegExp(r'\s*```$'), '');
      }
      final parsed = jsonDecode(cleaned);
      if (parsed is Map<String, dynamic>) return parsed;
    } catch (_) {}
    return null;
  }

  AiChatMessageEntity toEntity() {
    return AiChatMessageEntity(
      id: id,
      sessionId: sessionId,
      role: role,
      content: content,
      createdAt: createdAt,
      attachments: attachments.map((e) => e.toEntity()).toList(),
      suggestedFollowUps: suggestedFollowUps,
      audioPath: audioPath,
    );
  }
}

