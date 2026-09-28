import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../asks/domain/entities/ask_flow_entity.dart';
import '../../../asks/domain/entities/ask_match_peer_entity.dart';
import '../../../asks/domain/entities/ask_submission_entity.dart';
import '../../../asks/domain/entities/ask_type_entity.dart';
import '../../../peers/domain/entities/peer_entity.dart';
import '../../domain/entities/timeline_item_entity.dart';

class TimelineAskHelper {
  const TimelineAskHelper._();

  static void handleICanHelp(BuildContext context, TimelineItemEntity item) {
    final ask = item.askData ?? {};
    final askId = (ask['id'] ?? item.id).toString();
    final flowMap = ask['flow'] is Map ? ask['flow'] as Map : {};
    final typeMap = ask['type'] is Map ? ask['type'] as Map : {};

    String flowCode = (flowMap['code'] ?? '').toString().toLowerCase().trim();
    if (flowCode.isEmpty) {
      if (item.tags.contains('help') || item.tags.contains('get_help')) {
        flowCode = 'help';
      } else if (item.tags.contains('referral') || item.tags.contains('intro')) {
        flowCode = 'referral';
      } else {
        flowCode = 'collaboration';
      }
    }

    final flowName = (flowMap['name'] ??
            (flowCode == 'help'
                ? 'Get Help'
                : (flowCode == 'referral'
                    ? 'Ask for an Introduction'
                    : 'Find a Collaborator')))
        .toString();

    final flow = AskFlowEntity(
      id: (flowMap['id'] ?? flowCode).toString(),
      code: flowCode,
      name: flowName,
      description: '',
    );

    final typeCode = (typeMap['code'] ?? '').toString();
    final typeName = (typeMap['name'] ??
            typeMap['label'] ??
            (typeCode.isNotEmpty
                ? typeCode
                    .replaceAll('_', ' ')
                    .split(' ')
                    .map(
                      (w) => w.isNotEmpty
                          ? '${w[0].toUpperCase()}${w.substring(1)}'
                          : '',
                    )
                    .join(' ')
                : flow.name))
        .toString();

    final typeId = (typeMap['id'] ?? (typeCode.isNotEmpty ? typeCode : 'general')).toString();

    final type = AskTypeEntity(
      id: typeId.isNotEmpty ? typeId : 'general',
      flowId: flow.id,
      code: typeCode.isNotEmpty ? typeCode : 'general',
      name: typeName,
    );

    final creator = ask['creator'] is Map ? ask['creator'] as Map : {};
    final creatorId = (creator['id'] ?? item.author?.id ?? '').toString();
    final creatorName =
        (creator['name'] ??
                creator['display_name'] ??
                item.author?.displayName ??
                'Peer')
            .toString();
    final creatorCompany =
        (creator['company_name'] ??
                creator['designation'] ??
                item.author?.companyName ??
                item.author?.designation ??
                '')
            .toString();
    final creatorPhoto =
        (creator['profile_photo_url'] ??
                creator['profile_photo_image'] ??
                item.author?.profilePhotoUrl)
            ?.toString();
    final creatorCity = (creator['city'] ?? creator['location'] ?? '')
        .toString();

    final peer = AskMatchPeerEntity(
      id: creatorId,
      name: creatorName,
      businessType: creatorCompany,
      location: creatorCity,
      typeLabel: type.name,
      isTypeMatched: true,
      capitalLabel: '',
      isCapitalMatched: true,
      stageLabel: '',
      isStageMatched: true,
      peer: PeerEntity(
        id: creatorId,
        displayName: creatorName,
        companyName: creatorCompany,
        profilePhotoUrl: creatorPhoto,
      ),
    );

    final submission = AskSubmissionEntity(
      flow: flow,
      type: type,
      goal: (ask['title'] ?? item.contentText).toString(),
    );

    Navigator.of(context).pushNamed(
      AppRoutes.askExpressInterest,
      arguments: {'peer': peer, 'submission': submission, 'askId': askId},
    );
  }

  static void handleViewMyAsk(BuildContext context, TimelineItemEntity item) {
    final ask = item.askData ?? {};
    final askId = (ask['id'] ?? item.id).toString();
    final title = (ask['title'] ?? item.contentText).toString();
    final flowMap = ask['flow'] is Map ? ask['flow'] as Map : {};
    final flowName = (flowMap['name'] ?? 'Ask').toString();

    Navigator.of(context).pushNamed(
      AppRoutes.askResponses,
      arguments: {
        'askId': askId,
        'askTitle': title,
        'flowName': flowName,
      },
    );
  }

  static String formatTiming(String? raw) {
    if (raw == null || raw.isEmpty) return 'This week';
    switch (raw.toLowerCase().replaceAll(' ', '_')) {
      case 'today':
        return 'Today';
      case 'this_week':
        return 'This week';
      case 'this_month':
        return 'This month';
      case 'three_months':
        return '3 months';
      case 'no_rush':
        return 'No rush';
      default:
        return raw
            .replaceAll('_', ' ')
            .split(' ')
            .map(
              (w) =>
                  w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
            )
            .join(' ');
    }
  }
}
