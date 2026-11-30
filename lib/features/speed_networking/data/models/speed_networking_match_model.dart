import 'peer_profile_model.dart';

class SpeedNetworkingMatchModel {
  final String eventId;
  final String title;
  final int currentRound;
  final int totalRounds;
  final int roundDurationSeconds;
  final int breakDurationSeconds;
  final int remainingSeconds;
  final String channelId;
  final String agoraToken;
  final String? agoraAppId;
  final bool isBreakRound;
  final bool isWaiting;
  final bool hasMetAllPeers;
  final bool completed;
  final String? message;
  final PeerProfileModel? peer;
  final String status;
  final bool requiresPayment;
  final bool canJoin;
  final bool circleRestricted;
  final String? registrationId;
  final Map<String, dynamic>? razorpayPayload;
  final List<PeerProfileModel> interactedPeers;
  final String? matchId;
  final String matchStatus;
  final String myDecision;
  final String peerDecision;
  final bool bothAccepted;
  final int previewDurationSeconds;
  final DateTime? callStartedAt;
  final DateTime? callExpiresAt;
  final DateTime? previewExpiresAt;
  final DateTime? serverTime;
  final bool isRecycledSkip;
  final int skipCount;
  final int maxSkipLimit;
  final String? nextStep;
  final bool isPaused;
  final bool canExtend;
  final bool extensionUsed;
  final int extendCount;
  final int maxExtendLimit;

  SpeedNetworkingMatchModel({
    required this.eventId,
    required this.title,
    required this.currentRound,
    required this.totalRounds,
    required this.roundDurationSeconds,
    required this.breakDurationSeconds,
    required this.remainingSeconds,
    required this.channelId,
    required this.agoraToken,
    this.agoraAppId,
    required this.isBreakRound,
    required this.isWaiting,
    required this.hasMetAllPeers,
    required this.completed,
    this.message,
    this.peer,
    this.status = 'success',
    this.requiresPayment = false,
    this.canJoin = true,
    this.circleRestricted = false,
    this.registrationId,
    this.razorpayPayload,
    this.interactedPeers = const [],
    this.matchId,
    this.matchStatus = 'preview',
    this.myDecision = 'pending',
    this.peerDecision = 'pending',
    this.bothAccepted = false,
    this.previewDurationSeconds = 15,
    this.callStartedAt,
    this.callExpiresAt,
    this.previewExpiresAt,
    this.serverTime,
    this.isRecycledSkip = false,
    this.skipCount = 0,
    this.maxSkipLimit = 2,
    this.nextStep,
    this.isPaused = false,
    this.canExtend = true,
    this.extensionUsed = false,
    this.extendCount = 0,
    this.maxExtendLimit = 5,
  });

  factory SpeedNetworkingMatchModel.fromJson(Map<String, dynamic> json) {
    // Top level or nested inside data
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final status = (json['status'] ?? data['status'] ?? 'success')
        .toString()
        .toLowerCase();
    final requiresPayment =
        json['requires_payment'] == true ||
        json['requires_payment'] == 1 ||
        json['requires_payment'] == '1' ||
        data['requires_payment'] == true ||
        data['requires_payment'] == 1 ||
        data['requires_payment'] == '1' ||
        json['payment_required'] == true ||
        json['payment_required'] == 1 ||
        json['payment_required'] == '1' ||
        data['payment_required'] == true ||
        data['payment_required'] == 1 ||
        data['payment_required'] == '1' ||
        status == 'payment_required';

    final circleRestricted =
        json['circle_restricted'] == true ||
        data['circle_restricted'] == true ||
        status == 'circle_restricted';

    final isRegistrationRequired =
        status == 'registration_required' ||
        json['registration_required'] == true ||
        data['registration_required'] == true;

    final isAccessRestricted =
        circleRestricted ||
        isRegistrationRequired ||
        status == 'forbidden' ||
        status == 'access_restricted' ||
        json['can_join'] == false ||
        data['can_join'] == false;

    final canJoin = !isAccessRestricted && !requiresPayment;

    final matchId = (data['match_id'] ?? json['match_id'])?.toString();
    final matchStatus = (data['match_status'] ?? json['match_status'] ?? status)
        .toString()
        .toLowerCase();
    final myDecision = (data['my_decision'] ?? json['my_decision'] ?? 'pending')
        .toString()
        .toLowerCase();
    final peerDecision =
        (data['peer_decision'] ?? json['peer_decision'] ?? 'pending')
            .toString()
            .toLowerCase();
    final bothAccepted =
        data['both_accepted'] == true ||
        json['both_accepted'] == true ||
        matchStatus == 'in_call' ||
        matchStatus == 'connected' ||
        (myDecision == 'accepted' && peerDecision == 'accepted');
    final previewDurationSeconds =
        _parseInt(data['preview_duration_seconds']) ??
        _parseInt(json['preview_duration_seconds']) ??
        15;
    final callStartedAt = _parseDateTime(
      data['call_started_at'] ?? json['call_started_at'],
    );
    final callExpiresAt = _parseDateTime(
      data['call_expires_at'] ??
          data['expires_at'] ??
          json['call_expires_at'] ??
          json['expires_at'],
    );
    final previewExpiresAt = _parseDateTime(
      data['preview_expires_at'] ?? json['preview_expires_at'],
    );
    final serverTime = _parseDateTime(
      data['server_time'] ??
          data['server_timestamp'] ??
          json['server_time'] ??
          json['server_timestamp'],
    );
    final isRecycledSkip =
        data['is_recycled_skip'] == true || json['is_recycled_skip'] == true;
    final skipCount =
        _parseInt(data['skip_count']) ?? _parseInt(json['skip_count']) ?? 0;
    final maxSkipLimit =
        _parseInt(data['max_skip_limit']) ??
        _parseInt(json['max_skip_limit']) ??
        2;
    final nextStep = (data['next_step'] ?? json['next_step'])?.toString();
    final isPaused = data['is_paused'] == true || json['is_paused'] == true;
    final extensionUsed =
        data['extension_used'] == true || json['extension_used'] == true;
    final extendCount =
        _parseInt(data['extend_count']) ??
        _parseInt(data['extensions_count']) ??
        _parseInt(json['extend_count']) ??
        _parseInt(json['extensions_count']) ??
        (extensionUsed ? 1 : 0);
    final maxExtendLimit =
        _parseInt(data['max_extend_limit']) ??
        _parseInt(data['max_extensions']) ??
        _parseInt(json['max_extend_limit']) ??
        _parseInt(json['max_extensions']) ??
        5;
    final rawCanExtend = data['can_extend'] ?? json['can_extend'];
    final canExtend = rawCanExtend != null
        ? (rawCanExtend == true || rawCanExtend == 1 || rawCanExtend == '1')
        : (extendCount < maxExtendLimit);

    Map<String, dynamic>? rzPayload;
    if (data['razorpay'] is Map<String, dynamic>) {
      rzPayload = Map<String, dynamic>.from(data['razorpay'] as Map);
    } else if (json['razorpay'] is Map<String, dynamic>) {
      rzPayload = Map<String, dynamic>.from(json['razorpay'] as Map);
    }
    if (rzPayload != null) {
      if (rzPayload['key'] == null && rzPayload['key_id'] != null) {
        rzPayload['key'] = rzPayload['key_id'];
      }
      if (rzPayload['key_id'] == null && rzPayload['key'] != null) {
        rzPayload['key_id'] = rzPayload['key'];
      }
    }

    return SpeedNetworkingMatchModel(
      eventId: (data['event_id'] ?? data['id'] ?? json['event_id'] ?? '')
          .toString(),
      title:
          (data['title'] ??
                  data['event_title'] ??
                  json['title'] ??
                  json['event_title'] ??
                  '')
              .toString(),
      currentRound:
          _parseInt(data['current_round']) ??
          _parseInt(json['current_round']) ??
          0,
      totalRounds:
          _parseInt(data['total_rounds']) ??
          _parseInt(json['total_rounds']) ??
          0,
      roundDurationSeconds:
          _parseInt(data['round_duration_seconds']) ??
          _parseInt(data['meeting_duration_seconds']) ??
          _parseInt(json['round_duration_seconds']) ??
          _parseInt(json['meeting_duration_seconds']) ??
          0,
      breakDurationSeconds:
          _parseInt(data['break_duration_seconds']) ??
          _parseInt(json['break_duration_seconds']) ??
          20,
      remainingSeconds:
          _parseInt(data['remaining_seconds']) ??
          _parseInt(json['remaining_seconds']) ??
          0,
      channelId:
          (data['channel_id'] ??
                  data['channel'] ??
                  data['channel_name'] ??
                  data['room_id'] ??
                  json['channel_id'] ??
                  json['channel'] ??
                  '')
              .toString(),
      agoraToken:
          (data['agora_token'] ??
                  data['token'] ??
                  data['rtc_token'] ??
                  json['agora_token'] ??
                  json['token'] ??
                  '')
              .toString(),
      agoraAppId:
          (data['agora_app_id'] ??
                  data['app_id'] ??
                  json['agora_app_id'] ??
                  json['app_id'])
              ?.toString(),
      isBreakRound:
          data['is_break_round'] == true || json['is_break_round'] == true,
      isWaiting:
          data['is_waiting'] == true ||
          json['is_waiting'] == true ||
          status == 'waiting' ||
          status == 'queued' ||
          status == 'idle',
      hasMetAllPeers:
          data['has_met_all_peers'] == true ||
          json['has_met_all_peers'] == true,
      completed: data['completed'] == true || json['completed'] == true,
      message: (json['message'] ?? data['message'])?.toString(),
      peer: data['peer'] != null && data['peer'] is Map<String, dynamic>
          ? PeerProfileModel.fromJson(data['peer'] as Map<String, dynamic>)
          : (json['peer'] != null && json['peer'] is Map<String, dynamic>
                ? PeerProfileModel.fromJson(
                    json['peer'] as Map<String, dynamic>,
                  )
                : null),
      status: status,
      requiresPayment: requiresPayment,
      canJoin: canJoin,
      circleRestricted: circleRestricted,
      registrationId: (data['registration_id'] ?? json['registration_id'])
          ?.toString(),
      razorpayPayload: rzPayload,
      matchId: matchId,
      matchStatus: matchStatus,
      myDecision: myDecision,
      peerDecision: peerDecision,
      bothAccepted: bothAccepted,
      previewDurationSeconds: previewDurationSeconds,
      callStartedAt: callStartedAt,
      callExpiresAt: callExpiresAt,
      previewExpiresAt: previewExpiresAt,
      serverTime: serverTime,
      isRecycledSkip: isRecycledSkip,
      skipCount: skipCount,
      maxSkipLimit: maxSkipLimit,
      nextStep: nextStep,
      isPaused: isPaused,
      canExtend: canExtend,
      extensionUsed: extensionUsed,
      extendCount: extendCount,
      maxExtendLimit: maxExtendLimit,
      interactedPeers: () {
        final raw =
            data['interacted_peers'] ??
            data['peers_met'] ??
            json['interacted_peers'] ??
            json['peers_met'];
        if (raw is List) {
          final list = <PeerProfileModel>[];
          for (final item in raw) {
            if (item is Map<String, dynamic>) {
              list.add(PeerProfileModel.fromJson(item));
            }
          }
          return list;
        }
        return const <PeerProfileModel>[];
      }(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    var s = value.toString().trim();
    if (s.isEmpty) return null;
    if (!s.endsWith('Z') &&
        !s.contains('+') &&
        !RegExp(r'T?\d{2}:\d{2}:\d{2}-\d{2}').hasMatch(s)) {
      s = '${s.replaceAll(' ', 'T')}Z';
    }
    return DateTime.tryParse(s)?.toUtc();
  }

  Map<String, dynamic> toJson() {
    return {
      'event_id': eventId,
      'title': title,
      'current_round': currentRound,
      'total_rounds': totalRounds,
      'round_duration_seconds': roundDurationSeconds,
      'break_duration_seconds': breakDurationSeconds,
      'remaining_seconds': remainingSeconds,
      'channel_id': channelId,
      'agora_token': agoraToken,
      'agora_app_id': agoraAppId,
      'is_break_round': isBreakRound,
      'is_waiting': isWaiting,
      'has_met_all_peers': hasMetAllPeers,
      'completed': completed,
      'message': message,
      'peer': peer?.toJson(),
      'status': status,
      'requires_payment': requiresPayment,
      'can_join': canJoin,
      'circle_restricted': circleRestricted,
      'registration_id': registrationId,
      'razorpay': razorpayPayload,
      'match_id': matchId,
      'match_status': matchStatus,
      'my_decision': myDecision,
      'peer_decision': peerDecision,
      'both_accepted': bothAccepted,
      'preview_duration_seconds': previewDurationSeconds,
      if (callStartedAt != null)
        'call_started_at': callStartedAt!.toIso8601String(),
      if (callExpiresAt != null)
        'call_expires_at': callExpiresAt!.toIso8601String(),
      if (previewExpiresAt != null)
        'preview_expires_at': previewExpiresAt!.toIso8601String(),
      if (serverTime != null) 'server_time': serverTime!.toIso8601String(),
      'is_recycled_skip': isRecycledSkip,
      'skip_count': skipCount,
      'max_skip_limit': maxSkipLimit,
      if (nextStep != null) 'next_step': nextStep,
      'is_paused': isPaused,
    };
  }
}
